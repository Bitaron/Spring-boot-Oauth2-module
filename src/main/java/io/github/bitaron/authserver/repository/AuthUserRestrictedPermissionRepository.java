package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthUserRestrictedPermission;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AuthUserRestrictedPermissionRepository extends JpaRepository<AuthUserRestrictedPermission, Long> {
    List<AuthUserRestrictedPermission> findByUserId(Long userId);
}