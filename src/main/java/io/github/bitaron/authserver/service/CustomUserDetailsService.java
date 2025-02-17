package io.github.bitaron.authserver.service;

import io.github.bitaron.authserver.entity.custom.AuthUser;
import io.github.bitaron.authserver.entity.custom.AuthUserRole;
import io.github.bitaron.authserver.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class CustomUserDetailsService implements UserDetailsService {


    @Autowired
    private AuthUserRepository authUserRepository;

    @Autowired
    private AuthUserRoleRepository authUserRoleRepository;

    @Autowired
    private AuthRolePermissionRepository authRolePermissionRepository;

    @Autowired
    private AuthUserPermissionRepository authUserPermissionRepository;

    @Autowired
    private AuthUserRestrictedPermissionRepository authUserRestrictedPermissionRepository;

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        AuthUser authUser = authUserRepository.findByUserName(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));

        // Check user status
        if (!"ACTIVE".equals(authUser.getStatus())) {
            throw new UsernameNotFoundException("User account is not active");
        }

        // Fetch roles and permissions
        List<AuthUserRole> userRoles = authUserRoleRepository.findByUserId(authUser.getId());
        Set<SimpleGrantedAuthority> authorities = new HashSet<>();

        // Add role-based permissions
        userRoles.stream()
            .map(role -> new SimpleGrantedAuthority("ROLE_" + role.getRole().getRoleName()))
            .forEach(authorities::add);

        // Add role-specific permissions
        userRoles.stream()
            .flatMap(role -> authRolePermissionRepository.findByRoleId(role.getRole().getId()).stream())
            .map(permission -> new SimpleGrantedAuthority(permission.getPermission().getPermissionName()))
            .forEach(authorities::add);

        // Add direct user permissions
        authUserPermissionRepository.findByUserId(authUser.getId()).stream()
            .map(permission -> new SimpleGrantedAuthority(permission.getPermission().getPermissionName()))
            .forEach(authorities::add);

        // Remove restricted permissions
        Set<String> restrictedPermissions = authUserRestrictedPermissionRepository.findByUserId(authUser.getId())
            .stream()
            .map(restrictedPermission -> restrictedPermission.getPermission().getPermissionName())
            .collect(Collectors.toSet());

        authorities.removeIf(authority -> restrictedPermissions.contains(authority.getAuthority()));

        return User.builder()
            .username(authUser.getUserName())
            .password(authUser.getPasswordHash())
            .authorities(authorities)
            .accountExpired(false)
            .accountLocked(false)
            .credentialsExpired(false)
            .disabled(false)
            .build();
    }

}