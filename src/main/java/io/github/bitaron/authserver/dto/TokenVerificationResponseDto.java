package io.github.bitaron.authserver.dto;

public class TokenVerificationResponseDto {
    private boolean valid;
    private String username;
    private String[] roles;
    private String[] permissions;

    // Getters and setters
}