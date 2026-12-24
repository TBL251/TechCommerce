package com.techcommerce.auth;

import com.techcommerce.commerce.CommerceGuestCartMerger;
import com.techcommerce.commerce.CommerceService;
import com.techcommerce.common.cart.GuestCartMerger;
import com.techcommerce.common.validation.ValidationUtils;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.Model;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.Instant;
import java.util.Optional;

@Controller
@RequestMapping("/auth")
public class AuthController {

    private static final int MAX_FAILED_ATTEMPTS = 5;
    private static final long LOCK_DURATION_SECONDS = 900; // 15 minutes

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final RegistrationService registrationService;
    private final LoginAttemptService loginAttemptService;
    private final java.util.List<GuestCartMerger> guestCartMergers;

    public AuthController(
            UserRepository userRepository,
            RefreshTokenRepository refreshTokenRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            RegistrationService registrationService,
            LoginAttemptService loginAttemptService,
            @Autowired(required = false) java.util.List<GuestCartMerger> guestCartMergers
    ) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.registrationService = registrationService;
        this.loginAttemptService = loginAttemptService;
        this.guestCartMergers = guestCartMergers != null ? guestCartMergers : java.util.List.of();
    }

    @GetMapping("/login")
    public String loginPage(@RequestParam(required = false) String error,
                            @RequestParam(required = false) String logout,
                            Model model) {
        if (StringUtils.hasText(error)) {
            model.addAttribute("error", "Đăng nhập không thành công hoặc tài khoản đã bị khóa.");
        }
        if (StringUtils.hasText(logout)) {
            model.addAttribute("message", "Bạn đã đăng xuất khỏi hệ thống.");
        }
        return "auth/login";
    }

    @PostMapping("/login")
    @Transactional
    public String login(
            @RequestParam String email,
            @RequestParam String password,
            HttpServletRequest request,
            HttpServletResponse response,
            Model model
    ) {
        String cleanEmail = email != null ? email.trim().toLowerCase() : "";
        String clientIp = request.getRemoteAddr();
        Instant now = Instant.now();
        model.addAttribute("email", cleanEmail);

        if (loginAttemptService.isLocked(clientIp, cleanEmail, now)
                || loginAttemptService.isDistributedLocked(cleanEmail, now)) {
            response.setStatus(HttpStatus.LOCKED.value());
            model.addAttribute("error", "Tài khoản đang bị tạm khóa 15 phút trên thiết bị này do nhập sai mật khẩu quá 5 lần.");
            return "auth/login";
        }

        Optional<User> userOpt = userRepository.findByEmailIgnoreCase(cleanEmail);
        if (userOpt.isEmpty()) {
            loginAttemptService.recordFailure(clientIp, cleanEmail, now);
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            model.addAttribute("error", "Email hoặc mật khẩu không chính xác.");
            return "auth/login";
        }

        User user = userOpt.get();

        if (!user.isEnabled()) {
            response.setStatus(HttpStatus.FORBIDDEN.value());
            model.addAttribute("error", "Tài khoản của bạn đã bị khóa bởi quản trị viên.");
            return "auth/login";
        }

        if (user.isCurrentlyLocked(now) && !loginAttemptService.hasTrackedFailuresForEmail(cleanEmail, now)) {
            response.setStatus(HttpStatus.LOCKED.value());
            model.addAttribute("error", "Tài khoản đang bị tạm khóa 15 phút do nhập sai mật khẩu quá 5 lần.");
            return "auth/login";
        }

        if (!StringUtils.hasText(user.getPasswordHash())) {
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            model.addAttribute("error", "Tài khoản này được tạo bằng Google. Vui lòng đăng nhập bằng Google hoặc dùng Quên mật khẩu.");
            return "auth/login";
        }

        if (!passwordEncoder.matches(password != null ? password : "", user.getPasswordHash())) {
            boolean ipLocked = loginAttemptService.recordFailure(clientIp, cleanEmail, now);
            int attempts = user.getFailedLoginAttempts() + 1;
            user.setFailedLoginAttempts(attempts);
            if (ipLocked || loginAttemptService.isDistributedLocked(cleanEmail, now)) {
                user.setLockedUntil(now.plusSeconds(LOCK_DURATION_SECONDS));
            }
            userRepository.save(user);
            response.setStatus(HttpStatus.UNAUTHORIZED.value());
            model.addAttribute("error", "Email hoặc mật khẩu không chính xác.");
            return "auth/login";
        }

        loginAttemptService.recordSuccess(clientIp, cleanEmail);
        user.setFailedLoginAttempts(0);
        user.setLockedUntil(null);
        userRepository.save(user);

        issueTokensAndMergeCart(user, request, response);
        if ("ADMIN".equals(user.getRole())) {
            return "redirect:/admin/users";
        }
        if ("STAFF".equals(user.getRole())) {
            return "redirect:/admin/dashboard";
        }
        return "redirect:/";
    }

    @GetMapping("/register")
    public String registerPage() {
        return "auth/register";
    }

    @PostMapping("/register/send-otp")
    public String sendOtp(
            @RequestParam String fullName,
            @RequestParam String email,
            @RequestParam(required = false) String phone,
            @RequestParam String password,
            @RequestParam String confirmPassword,
            HttpServletResponse response,
            Model model
    ) {
        String cleanEmail = email != null ? email.trim().toLowerCase() : "";
        model.addAttribute("fullName", fullName);
        model.addAttribute("email", cleanEmail);
        model.addAttribute("phone", phone);

        if (!StringUtils.hasText(fullName) || !StringUtils.hasText(cleanEmail)) {
            response.setStatus(HttpStatus.BAD_REQUEST.value());
            model.addAttribute("error", "Vui lòng nhập đầy đủ họ tên và email.");
            return "auth/register";
        }
        if (fullName.trim().length() > 150) {
            response.setStatus(HttpStatus.BAD_REQUEST.value());
            model.addAttribute("error", "Họ và tên không được vượt quá 150 ký tự.");
            return "auth/register";
        }
        if (!ValidationUtils.isValidEmail(cleanEmail)) {
            response.setStatus(HttpStatus.BAD_REQUEST.value());
            model.addAttribute("error", "Địa chỉ email không đúng định dạng hợp lệ.");
            return "auth/register";
        }
        String normalizedPhone = null;
        if (StringUtils.hasText(phone)) {
            if (!ValidationUtils.isValidVietnamPhone(phone)) {
                response.setStatus(HttpStatus.BAD_REQUEST.value());
                model.addAttribute("error", "Số điện thoại không hợp lệ (gồm 10-11 chữ số bắt đầu bằng 0).");
                return "auth/register";
            }
            normalizedPhone = ValidationUtils.normalizePhone(phone);
        }
        if (!ValidationUtils.isValidPassword(password) || !password.equals(confirmPassword)) {
            response.setStatus(HttpStatus.BAD_REQUEST.value());
            model.addAttribute("error", ValidationUtils.isValidPassword(password)
                    ? "Mật khẩu xác nhận không khớp." : ValidationUtils.PASSWORD_RULE);
            return "auth/register";
        }

        RegistrationService.SendOtpResult result = registrationService.sendOtp(
                cleanEmail, fullName.trim(), normalizedPhone, password
        );

        if (result == RegistrationService.SendOtpResult.EMAIL_TAKEN) {
            response.setStatus(HttpStatus.CONFLICT.value());
            model.addAttribute("error", "Email này đã được đăng ký trong hệ thống.");
            return "auth/register";
        }
        if (result == RegistrationService.SendOtpResult.TOO_SOON) {
            response.setStatus(HttpStatus.TOO_MANY_REQUESTS.value());
            model.addAttribute("error", "Mã xác nhận vừa được gửi tới email này. Vui lòng đợi 60 giây rồi thử lại.");
            return "auth/register";
        }

        model.addAttribute("otpSent", true);
        model.addAttribute("maskedEmail", maskEmail(cleanEmail));
        return "auth/register-otp";
    }

    @PostMapping("/register/verify-otp")
    @Transactional
    public String verifyOtp(
            @RequestParam String email,
            @RequestParam String otp,
            HttpServletRequest request,
            HttpServletResponse response,
            Model model
    ) {
        String cleanEmail = email != null ? email.trim().toLowerCase() : "";
        model.addAttribute("maskedEmail", maskEmail(cleanEmail));
        model.addAttribute("email", cleanEmail);

        RegistrationService.VerifyOtpAndCreateResult result = registrationService.verifyOtpAndCreate(cleanEmail, otp);

        switch (result.status()) {
            case OK -> {
                issueTokensAndMergeCart(result.user(), request, response);
                return "redirect:/";
            }
            case EMAIL_TAKEN -> {
                if (JwtService.readCookie(request, JwtService.ACCESS_COOKIE_NAME).isPresent()) {
                    return "redirect:/";
                }
                response.setStatus(HttpStatus.CONFLICT.value());
                model.addAttribute("error", "Email này đã được đăng ký. Vui lòng đăng nhập.");
                return "auth/register-otp";
            }
            case EXPIRED -> {
                response.setStatus(HttpStatus.GONE.value());
                model.addAttribute("error", "Mã OTP đã hết hạn (10 phút). Vui lòng đăng ký lại.");
                return "auth/register-otp";
            }
            case MAX_ATTEMPTS -> {
                response.setStatus(HttpStatus.TOO_MANY_REQUESTS.value());
                model.addAttribute("error", "Nhập sai quá 5 lần. Vui lòng đăng ký lại để nhận mã mới.");
                return "auth/register-otp";
            }
            default -> {
                response.setStatus(HttpStatus.UNAUTHORIZED.value());
                model.addAttribute("error", "Mã OTP không đúng. Vui lòng kiểm tra lại email.");
                return "auth/register-otp";
            }
        }
    }

    @PostMapping("/logout")
    @Transactional
    public String logout(HttpServletRequest request, HttpServletResponse response) {
        Long userId = resolveLogoutUserId(request);
        if (userId != null) {
            userRepository.findById(userId).ifPresent(u -> {
                u.incrementTokenVersion();
                userRepository.save(u);
            });
            jwtService.revokeAllUserTokens(userId);
        }
        JwtService.readCookie(request, JwtService.REFRESH_COOKIE_NAME)
                .ifPresent(jwtService::revokeRefreshToken);

        jwtService.clearAuthCookies(response);
        var session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        SecurityContextHolder.clearContext();
        return "redirect:/auth/login?logout=true";
    }

    private Long resolveLogoutUserId(HttpServletRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof UserPrincipal principal && principal.id() != null) {
            return principal.id();
        }
        Optional<Long> fromAccess = JwtService.readCookie(request, JwtService.ACCESS_COOKIE_NAME)
                .flatMap(jwtService::parseAccessToken)
                .map(UserPrincipal::id);
        if (fromAccess.isPresent()) {
            return fromAccess.get();
        }
        return JwtService.readCookie(request, JwtService.REFRESH_COOKIE_NAME)
                .map(JwtService::sha256Hex)
                .flatMap(refreshTokenRepository::findByTokenHash)
                .map(RefreshToken::getUserId)
                .orElse(null);
    }

    private void issueTokensAndMergeCart(User user, HttpServletRequest request, HttpServletResponse response) {
        var oldSession = request.getSession(false);
        var guestSnapshot = CommerceGuestCartMerger.captureBeforeInvalidate(oldSession);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        if (guestSnapshot != null) {
            request.setAttribute(CommerceService.CAPTURED_GUEST_STATE_ATTR, guestSnapshot);
        }
        SecurityContextHolder.clearContext();
        String accessToken = jwtService.generateAccessToken(user);
        String refreshToken = jwtService.issueRefreshToken(user.getId());
        jwtService.addAuthCookies(response, accessToken, refreshToken);

        Long selectedStoreId = JwtService.readCookie(request, "SELECTED_STORE_ID")
                .map(val -> {
                    try { return Long.valueOf(val); } catch (NumberFormatException e) { return null; }
                })
                .orElse(null);
        Long userId = user.getId();
        for (GuestCartMerger merger : guestCartMergers) {
            merger.mergeGuestCart(userId, selectedStoreId, request, response);
        }
    }

    private static String maskEmail(String email) {
        int atIdx = email.indexOf('@');
        if (atIdx <= 2) return email;
        return email.substring(0, 2) + "***" + email.substring(atIdx);
    }
}
