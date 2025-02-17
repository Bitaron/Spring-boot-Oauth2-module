package io.github.bitaron.authserver.repository;

import io.github.bitaron.authserver.entity.custom.AuthUser;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface AuthUserRepository extends JpaRepository<AuthUser, Long> {
    Optional<AuthUser> findByUserName(String userName);
}