package io.github.bitaron.authserver.service;

import io.github.bitaron.authserver.entity.custom.AuthUser;
import io.github.bitaron.authserver.repository.AuthUserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.oauth2.core.oidc.OidcUserInfo;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class OidcUserInfoService {

    @Autowired
    private AuthUserRepository authUserRepository;


    public OidcUserInfo loadUser(String username) {
        Optional<AuthUser> optionalAuthUser = authUserRepository.findByUserName(username);
        if (optionalAuthUser.isEmpty()) {
            throw new UsernameNotFoundException("Invalid username");
        }
        AuthUser user = optionalAuthUser.get();
        return OidcUserInfo.builder()
                .subject(username)
                .name(user.getFullName())
                .email(user.getEmail())
                /*.givenName("First")
                .familyName("Last")
                .middleName("Middle")
                .nickname("User")
                .preferredUsername(username)
                .profile("https://example.com/" + username)
                .picture("https://example.com/" + username + ".jpg")
                .website("https://example.com")
                .email(username + "@example.com")
                .emailVerified(true)
                .gender("female")
                .birthdate("1970-01-01")
                .zoneinfo("Europe/Paris")
                .locale("en-US")
                .phoneNumber("+1 (604) 555-1234;ext=5678")
                .phoneNumberVerified(false)
                .updatedAt("1970-01-01T00:00:00Z")*/
                .build();
    }
}
