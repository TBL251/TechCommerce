package com.techcommerce.config;

import com.techcommerce.auth.JwtAuthenticationFilter;
import com.techcommerce.auth.JwtService;
import com.techcommerce.auth.OAuth2AuthenticationSuccessHandler;
import jakarta.servlet.DispatcherType;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.config.oauth2.client.CommonOAuth2Provider;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.client.registration.ClientRegistration;
import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.client.registration.InMemoryClientRegistrationRepository;
import org.springframework.security.oauth2.client.web.DefaultOAuth2AuthorizationRequestResolver;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.security.web.csrf.CsrfException;
import org.springframework.security.web.header.writers.ReferrerPolicyHeaderWriter;
import org.springframework.security.web.header.writers.StaticHeadersWriter;
import org.springframework.util.StringUtils;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;
import org.springframework.web.util.ServletRequestPathUtils;

@Configuration
public class SecurityConfig {

    private static final String[] PUBLIC_PAGES = {
            "/api/payments/vnpay/ipn", "/api/health", "/api/products/suggest", "/api/reviews/**",
            "/", "/health-jsp", "/stores", "/stores/select", "/support",
            "/products", "/products/**", "/compare", "/wishlist", "/cart",
            "/payments/vnpay/return", "/assets/**", "/favicon.ico", "/sitemap.xml", "/robots.txt"
    };

    private static final String CONTENT_SECURITY_POLICY = String.join("; ",
            "default-src 'self'",
            "script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://static.cloudflareinsights.com",
            "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com https://cdn.jsdelivr.net",
            "font-src 'self' data: https://fonts.gstatic.com https://cdn.jsdelivr.net",
            "img-src 'self' data: https:",
            "connect-src 'self' ws: wss: https://cloudflareinsights.com",
            "frame-ancestors 'self'",
            "base-uri 'self'",
            "form-action 'self'"
    );

    // RSK-01 staged rollout: monitor inline script/handler violations without breaking legacy JSP interactions.
    private static final String CONTENT_SECURITY_POLICY_REPORT_ONLY = String.join("; ",
            "default-src 'self'",
            "script-src 'self' https://cdn.jsdelivr.net https://static.cloudflareinsights.com",
            "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com https://cdn.jsdelivr.net",
            "font-src 'self' data: https://fonts.gstatic.com https://cdn.jsdelivr.net",
            "img-src 'self' data: https:",
            "connect-src 'self' ws: wss: https://cloudflareinsights.com",
            "frame-ancestors 'self'",
            "base-uri 'self'",
            "form-action 'self'"
    );

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            JwtAuthenticationFilter jwtAuthenticationFilter,
            OAuth2AuthenticationSuccessHandler oAuth2SuccessHandler,
            @Qualifier("requestMappingHandlerMapping") RequestMappingHandlerMapping handlerMapping,
            @Value("${app.oauth2.google.client-id:}") String googleClientId,
            @Value("${app.oauth2.google.client-secret:}") String googleClientSecret
    ) throws Exception {
        http
                .csrf(csrf -> csrf.ignoringRequestMatchers("/error/**", "/ws/**"))
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED))
                .headers(headers -> headers
                        .frameOptions(frame -> frame.sameOrigin())
                        .contentTypeOptions(cto -> {})
                        .referrerPolicy(ref -> ref.policy(ReferrerPolicyHeaderWriter.ReferrerPolicy.STRICT_ORIGIN_WHEN_CROSS_ORIGIN))
                        .addHeaderWriter(new StaticHeadersWriter("Permissions-Policy", "camera=(), microphone=(), geolocation=(), payment=()"))
                        .addHeaderWriter(new StaticHeadersWriter("Content-Security-Policy-Report-Only", CONTENT_SECURITY_POLICY_REPORT_ONLY))
                        .contentSecurityPolicy(csp -> csp.policyDirectives(CONTENT_SECURITY_POLICY))
                )
                .authorizeHttpRequests(auth -> auth
                        .dispatcherTypeMatchers(DispatcherType.FORWARD, DispatcherType.ERROR).permitAll()
                        .requestMatchers("/WEB-INF/**").denyAll()
                        .requestMatchers("/ws/**").permitAll()
                        .requestMatchers("/admin/users/**", "/admin/stores/**", "/admin/catalog/**", "/admin/vouchers/**", "/admin/questions/*/delete").hasRole("ADMIN")
                        .requestMatchers("/admin/**", "/staff/**").hasAnyRole("ADMIN", "STAFF")
                        .requestMatchers(HttpMethod.DELETE, "/api/reviews/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.POST, "/products/*/reviews/*/delete").hasRole("ADMIN")
                        .requestMatchers("/profile/**", "/checkout/**", "/orders/**", "/order/success", "/returns/**", "/chat/**",
                                "/api/notifications/**", "/api/chat/thread", "/api/chat/send").authenticated()
                        .requestMatchers(HttpMethod.GET, PUBLIC_PAGES).permitAll()
                        .requestMatchers(HttpMethod.HEAD, PUBLIC_PAGES).permitAll()
                        .requestMatchers(
                                HttpMethod.POST,
                                "/api/chat/ai",
                                "/products/*/questions", "/products/*/stock-alert", "/compare/toggle", "/wishlist/toggle",
                                "/cart/add", "/cart/update", "/cart/remove", "/cart/save-later", "/cart/voucher"
                        ).permitAll()
                        .requestMatchers("/auth/**", "/oauth2/**", "/login/oauth2/**", "/error/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/**").authenticated()
                        .requestMatchers(HttpMethod.PUT, "/**").denyAll()
                        .requestMatchers(HttpMethod.DELETE, "/**").denyAll()
                        .requestMatchers(HttpMethod.PATCH, "/**").denyAll()
                        .requestMatchers(req -> (HttpMethod.GET.matches(req.getMethod()) || HttpMethod.HEAD.matches(req.getMethod()))
                                && !hasControllerHandler(handlerMapping, req)).permitAll()
                        .anyRequest().authenticated()
                )
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint((request, response, authException) -> {
                            if (request.getRequestURI().startsWith("/api/")) {
                                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                                response.setContentType("application/json;charset=UTF-8");
                                response.getWriter().write("{\"status\":401,\"error\":\"Vui lòng đăng nhập\"}");
                            } else if (request.getRequestURI().startsWith("/WEB-INF/")) {
                                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                            } else {
                                response.sendRedirect(request.getContextPath() + "/auth/login");
                            }
                        })
                        .accessDeniedHandler((request, response, accessDeniedException) -> {
                            if (request.getRequestURI().startsWith("/api/")) {
                                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                                response.setContentType("application/json;charset=UTF-8");
                                response.getWriter().write("{\"status\":403,\"error\":\"Từ chối truy cập\"}");
                            } else if (accessDeniedException instanceof CsrfException
                                    && request.getRequestURI().startsWith("/auth/")
                                    && JwtService.readCookie(request, JwtService.ACCESS_COOKIE_NAME).isPresent()) {
                                response.sendRedirect(request.getContextPath() + "/");
                            } else {
                                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                                request.getRequestDispatcher("/error/403").forward(request, response);
                            }
                        })
                )
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        if (StringUtils.hasText(googleClientId) && StringUtils.hasText(googleClientSecret)) {
            ClientRegistration googleReg = CommonOAuth2Provider.GOOGLE.getBuilder("google")
                    .clientId(googleClientId)
                    .clientSecret(googleClientSecret)
                    .scope("openid", "profile", "email")
                    .build();
            ClientRegistrationRepository repo = new InMemoryClientRegistrationRepository(googleReg);
            DefaultOAuth2AuthorizationRequestResolver authorizationRequestResolver =
                    new DefaultOAuth2AuthorizationRequestResolver(repo, "/oauth2/authorization");
            authorizationRequestResolver.setAuthorizationRequestCustomizer(
                    customizer -> customizer.additionalParameters(params -> params.put("prompt", "select_account consent"))
            );
            http.oauth2Login(oauth -> oauth
                    .clientRegistrationRepository(repo)
                    .authorizationEndpoint(authorization -> authorization
                            .authorizationRequestResolver(authorizationRequestResolver)
                    )
                    .loginPage("/auth/login")
                    .successHandler(oAuth2SuccessHandler)
            );
        }

        return http.build();
    }

    private static boolean hasControllerHandler(RequestMappingHandlerMapping handlerMapping, HttpServletRequest request) {
        try {
            if (!ServletRequestPathUtils.hasCachedPath(request)) {
                ServletRequestPathUtils.parseAndCache(request);
            }
            return handlerMapping.getHandler(request) != null;
        } catch (Exception ex) {
            return true;
        }
    }
}
