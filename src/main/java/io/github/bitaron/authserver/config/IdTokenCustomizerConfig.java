package io.github.bitaron.authserver.config;

import io.github.bitaron.authserver.service.OidcUserInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.oauth2.core.oidc.OidcUserInfo;
import org.springframework.security.oauth2.core.oidc.endpoint.OidcParameterNames;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClient;
import org.springframework.security.oauth2.server.authorization.token.JwtEncodingContext;
import org.springframework.security.oauth2.server.authorization.token.OAuth2TokenCustomizer;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;


public class IdTokenCustomizerConfig {

    @Autowired
    OidcUserInfoService oidcUserInfoService;

    @Bean
    public OAuth2TokenCustomizer<JwtEncodingContext> tokenCustomizer(
            OidcUserInfoService userInfoService) {
        return (context) -> {
            RegisteredClient registeredClient = context.getRegisteredClient();
            String clientId = registeredClient.getClientId();
            OidcUserInfo userInfo = userInfoService.loadUser(
                    context.getPrincipal().getName());
            Map<String, Object> allClaims = new HashMap<>(userInfo.getClaims());

            Set<String> roles = AuthorityUtils.authorityListToSet(context.getPrincipal().getAuthorities())
                    .stream()
                    .map(c -> c.replaceFirst("^ROLE_", ""))
                    .collect(Collectors.collectingAndThen(Collectors.toSet(), Collections::unmodifiableSet));

            allClaims.put("roles", roles);

            if (OidcParameterNames.ID_TOKEN.equals(context.getTokenType().getValue())) {

                context.getClaims().claims(claims ->
                        claims.putAll(allClaims));

            }
        };
    }
}