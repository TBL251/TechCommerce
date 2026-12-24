package com.techcommerce.config;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.realtime.WebSocketAuthInterceptor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.server.ServerHttpRequest;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.util.StringUtils;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;
import org.springframework.web.socket.server.support.DefaultHandshakeHandler;

import java.net.URI;
import java.security.Principal;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    private final WebSocketAuthInterceptor webSocketAuthInterceptor;
    private final String[] allowedOriginPatterns;

    public WebSocketConfig(
            WebSocketAuthInterceptor webSocketAuthInterceptor,
            @Value("${app.public-url:http://localhost:8080}") String publicUrl
    ) {
        this.webSocketAuthInterceptor = webSocketAuthInterceptor;
        this.allowedOriginPatterns = resolveAllowedOrigins(publicUrl);
    }

    static String[] resolveAllowedOrigins(String publicUrl) {
        Set<String> origins = new LinkedHashSet<>();
        origins.add("http://localhost:*");
        origins.add("http://127.0.0.1:*");
        if (StringUtils.hasText(publicUrl)) {
            try {
                URI uri = URI.create(publicUrl.trim());
                if (uri.getScheme() != null && uri.getHost() != null) {
                    String port = uri.getPort() > 0 ? ":" + uri.getPort() : "";
                    origins.add(uri.getScheme() + "://" + uri.getHost() + port);
                    if (!uri.getHost().startsWith("www.") && !"localhost".equals(uri.getHost()) && !"127.0.0.1".equals(uri.getHost())) {
                        origins.add(uri.getScheme() + "://www." + uri.getHost() + port);
                    }
                }
            } catch (IllegalArgumentException ignored) {
                // Keep safe defaults if publicUrl is malformed
            }
        }
        return origins.toArray(String[]::new);
    }

    @Override
    public void configureMessageBroker(MessageBrokerRegistry registry) {
        registry.enableSimpleBroker("/topic", "/queue");
        registry.setApplicationDestinationPrefixes("/app");
        registry.setUserDestinationPrefix("/user");
    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {
        registry.addEndpoint("/ws")
                .setAllowedOriginPatterns(allowedOriginPatterns)
                .addInterceptors(webSocketAuthInterceptor)
                .setHandshakeHandler(new DefaultHandshakeHandler() {
                    @Override
                    protected Principal determineUser(
                            ServerHttpRequest request,
                            WebSocketHandler wsHandler,
                            Map<String, Object> attributes
                    ) {
                        Object principal = attributes.get(WebSocketAuthInterceptor.ATTR_USER_PRINCIPAL);
                        if (principal instanceof UserPrincipal up) {
                            return new WebSocketAuthInterceptor.WsUserPrincipal(up);
                        }
                        return super.determineUser(request, wsHandler, attributes);
                    }
                })
                .withSockJS();
    }

    @Override
    public void configureClientInboundChannel(ChannelRegistration registration) {
        registration.interceptors(webSocketAuthInterceptor);
    }
}
