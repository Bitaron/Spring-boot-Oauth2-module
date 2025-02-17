package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthRolePermission;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AuthRolePermissionRepository extends JpaRepository<AuthRolePermission, Long> {
    List<AuthRolePermission> findByRoleId(Long roleId);
}