package io.github.bitaron.authserver.entity.custom;



import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
@Getter
@Setter
@Entity
@Table(name = "auth_user_restricted_permission")
public class AuthUserRestrictedPermission {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "user_id")
    private AuthUser user;

    @ManyToOne
    @JoinColumn(name = "permission_id")
    private AuthPermission permission;

    // Getters and setters
}