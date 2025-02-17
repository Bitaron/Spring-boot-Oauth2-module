package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthPermission;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AuthPermissionRepository extends JpaRepository<AuthPermission, Long> {
}