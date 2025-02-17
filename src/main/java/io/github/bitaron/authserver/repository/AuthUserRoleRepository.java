package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthUserRole;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AuthUserRoleRepository extends JpaRepository<AuthUserRole, Long> {
    List<AuthUserRole> findByUserId(Long userId);
}