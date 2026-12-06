package com.techcommerce.auth;

public record UserPrincipal(
        Long id,
        String email,
        String fullName,
        String role,
        Long storeId,
        int tokenVersion
) {
    public UserPrincipal(Long id, String email, String fullName, String role, Long storeId) {
        this(id, email, fullName, role, storeId, 0);
    }

    public static UserPrincipal from(User user) {
        return new UserPrincipal(
                user.getId(),
                user.getEmail(),
                user.getFullName(),
                user.getRole(),
                user.getStoreId(),
                user.getTokenVersion()
        );
    }

    public Long getId() {
        return id;
    }

    public String getEmail() {
        return email;
    }

    public String getFullName() {
        return fullName;
    }

    public String getRole() {
        return role;
    }

    public Long getStoreId() {
        return storeId;
    }

    public int getTokenVersion() {
        return tokenVersion;
    }
}
