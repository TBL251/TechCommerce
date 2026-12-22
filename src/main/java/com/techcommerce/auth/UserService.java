package com.techcommerce.auth;

import com.techcommerce.common.validation.ValidationUtils;
import com.techcommerce.store.StoreRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final StoreRepository storeRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final PasswordResetTokenRepository resetTokenRepository;

    public UserService(
            UserRepository userRepository,
            StoreRepository storeRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            PasswordResetTokenRepository resetTokenRepository
    ) {
        this.userRepository = userRepository;
        this.storeRepository = storeRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.resetTokenRepository = resetTokenRepository;
    }

    @Transactional(readOnly = true)
    public User getById(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy người dùng."));
    }

    @Transactional
    public User updateProfile(Long userId, String fullName, String phone) {
        if (!StringUtils.hasText(fullName)) {
            throw new IllegalArgumentException("Họ và tên không được để trống.");
        }
        String cleanName = ValidationUtils.requireMaxLength(fullName, 150, "Họ và tên");
        String normalizedPhone = null;
        if (StringUtils.hasText(phone)) {
            if (!ValidationUtils.isValidVietnamPhone(phone)) {
                throw new IllegalArgumentException("Số điện thoại không hợp lệ (gồm 10-11 chữ số bắt đầu bằng 0).");
            }
            normalizedPhone = ValidationUtils.normalizePhone(phone);
        }
        User user = getById(userId);
        user.setFullName(cleanName);
        user.setPhone(normalizedPhone);
        return userRepository.save(user);
    }

    @Transactional
    public User changePassword(Long userId, String currentPassword, String newPassword) {
        if (!ValidationUtils.isValidPassword(newPassword)) {
            throw new IllegalArgumentException(ValidationUtils.PASSWORD_RULE);
        }
        User user = getById(userId);
        if (StringUtils.hasText(user.getPasswordHash())) {
            if (!StringUtils.hasText(currentPassword) || !passwordEncoder.matches(currentPassword, user.getPasswordHash())) {
                throw new IllegalArgumentException("Mật khẩu hiện tại không chính xác.");
            }
            if (passwordEncoder.matches(newPassword, user.getPasswordHash())) {
                throw new IllegalArgumentException("Mật khẩu mới phải khác mật khẩu hiện tại.");
            }
        }
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        user.incrementTokenVersion();
        User saved = userRepository.save(user);
        jwtService.revokeAllUserTokens(userId);
        resetTokenRepository.invalidateAll(userId);
        return saved;
    }

    @Transactional
    public User createStaff(String fullName, String email, String phone, String password, Long storeId) {
        if (storeId == null || !storeRepository.existsById(storeId)) {
            throw new IllegalArgumentException("Nhân viên chi nhánh (STAFF) bắt buộc phải gắn với 1 chi nhánh hợp lệ.");
        }
        if (!StringUtils.hasText(fullName) || !StringUtils.hasText(email)) {
            throw new IllegalArgumentException("Vui lòng nhập đầy đủ họ tên và email nhân viên.");
        }
        String cleanName = ValidationUtils.requireMaxLength(fullName, 150, "Họ và tên nhân viên");
        String cleanEmail = email.trim().toLowerCase();
        if (!ValidationUtils.isValidEmail(cleanEmail)) {
            throw new IllegalArgumentException("Email nhân viên không đúng định dạng hợp lệ.");
        }
        String cleanPhone = null;
        if (StringUtils.hasText(phone)) {
            cleanPhone = ValidationUtils.requireMaxLength(phone, 20, "Số điện thoại nhân viên");
        }
        if (!ValidationUtils.isValidPassword(password)) {
            throw new IllegalArgumentException(ValidationUtils.PASSWORD_RULE);
        }
        if (userRepository.existsByEmailIgnoreCase(cleanEmail)) {
            throw new IllegalArgumentException("Email này đã tồn tại trong hệ thống.");
        }

        User staff = new User();
        staff.setEmail(cleanEmail);
        staff.setFullName(cleanName);
        staff.setPhone(cleanPhone);
        staff.setPasswordHash(passwordEncoder.encode(password));
        staff.setRole("STAFF");
        staff.setStoreId(storeId);
        staff.setAuthProvider("LOCAL");
        staff.setEnabled(true);
        return userRepository.save(staff);
    }

    @Transactional
    public User toggleUserEnabled(Long targetUserId) {
        return toggleUserEnabledInternal(null, targetUserId);
    }

    @Transactional
    public User toggleUserEnabled(Long actorUserId, Long targetUserId) {
        if (actorUserId == null) {
            throw new AccessDeniedException("Không xác định được tài khoản quản trị thực hiện thao tác.");
        }
        if (actorUserId.equals(targetUserId)) {
            throw new IllegalArgumentException("Không thể tự khóa tài khoản quản trị đang đăng nhập.");
        }
        return toggleUserEnabledInternal(actorUserId, targetUserId);
    }

    private User toggleUserEnabledInternal(Long actorUserId, Long targetUserId) {
        if (targetUserId == null) {
            throw new IllegalArgumentException("Mã người dùng không hợp lệ.");
        }
        User target = getById(targetUserId);

        if (target.isEnabled() && "ADMIN".equals(target.getRole())) {
            // Lock all active ADMIN rows so concurrent ADMIN disable requests serialize safely
            List<User> activeAdmins = userRepository.findActiveAdminsForUpdate();
            if (actorUserId != null) {
                boolean actorStillActiveAdmin = activeAdmins.stream()
                        .anyMatch(a -> a.getId().equals(actorUserId) && a.isEnabled());
                if (!actorStillActiveAdmin) {
                    throw new AccessDeniedException("Tài khoản quản trị thực hiện thao tác không còn hoạt động.");
                }
            }
            long otherActiveAdmins = activeAdmins.stream()
                    .filter(a -> !a.getId().equals(targetUserId) && a.isEnabled())
                    .count();
            if (otherActiveAdmins == 0) {
                throw new IllegalArgumentException("Không thể khóa quản trị viên hoạt động cuối cùng của hệ thống.");
            }
        } else if (actorUserId != null) {
            User actor = getById(actorUserId);
            if (!actor.isEnabled() || !"ADMIN".equals(actor.getRole())) {
                throw new AccessDeniedException("Chỉ quản trị viên đang hoạt động mới được thay đổi trạng thái tài khoản.");
            }
        }

        boolean nextState = !target.isEnabled();
        target.setEnabled(nextState);
        if (!nextState) {
            target.incrementTokenVersion();
        }
        User saved = userRepository.save(target);
        if (!nextState) {
            jwtService.revokeAllUserTokens(targetUserId);
        }
        return saved;
    }

    @Transactional(readOnly = true)
    public List<User> listAllUsers() {
        return userRepository.findAllByOrderByIdAsc();
    }
}
