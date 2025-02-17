package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthUserPermission;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AuthUserPermissionRepository extends JpaRepository<AuthUserPermission, Long> {
    List<AuthUserPermission> findByUserId(Long userId);
}