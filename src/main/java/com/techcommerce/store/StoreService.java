package com.techcommerce.store;

import com.techcommerce.catalog.CloudinaryService;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Optional;

@Service
public class StoreService {

    private final StoreRepository storeRepository;
    private final CloudinaryService cloudinaryService;

    public StoreService(StoreRepository storeRepository, CloudinaryService cloudinaryService) {
        this.storeRepository = storeRepository;
        this.cloudinaryService = cloudinaryService;
    }

    @Cacheable("activeStores")
    @Transactional(readOnly = true)
    public List<Store> findActiveStores() {
        return storeRepository.findByActiveTrueOrderByIdAsc();
    }

    @Transactional(readOnly = true)
    public List<Store> findAllStores() {
        return storeRepository.findAll(Sort.by(Sort.Direction.ASC, "id"));
    }

    @Transactional(readOnly = true)
    public Optional<Store> findById(Long id) {
        return storeRepository.findById(id);
    }

    @Transactional(readOnly = true)
    public Optional<Store> findByCode(String code) {
        return storeRepository.findByCode(code);
    }

    @CacheEvict(value = "activeStores", allEntries = true)
    @Transactional
    public Store createStore(String code, String name, String address, String city,
                             String phone, String openingHours, MultipartFile imageFile) {
        if (!StringUtils.hasText(code) || !StringUtils.hasText(name)) {
            throw new IllegalArgumentException("Mã chi nhánh và tên chi nhánh không được để trống.");
        }
        String cleanCode = code.trim().toUpperCase();
        if (storeRepository.findByCode(cleanCode).isPresent()) {
            throw new IllegalArgumentException("Mã chi nhánh " + cleanCode + " đã tồn tại.");
        }

        Store store = new Store();
        store.setCode(cleanCode);
        store.setName(name.trim());
        store.setAddress(StringUtils.hasText(address) ? address.trim() : "");
        store.setCity(StringUtils.hasText(city) ? city.trim() : "");
        store.setPhone(StringUtils.hasText(phone) ? phone.trim() : "");
        store.setOpeningHours(StringUtils.hasText(openingHours) ? openingHours.trim() : "08:00 - 21:30");
        store.setActive(true);

        if (imageFile != null && !imageFile.isEmpty()) {
            CloudinaryService.UploadResult uploaded = cloudinaryService.uploadImage(imageFile, "stores");
            store.setImageUrl(uploaded.url());
            store.setImagePublicId(uploaded.publicId());
        }
        return storeRepository.save(store);
    }

    @CacheEvict(value = "activeStores", allEntries = true)
    @Transactional
    public Store updateStore(Long id, String name, String address, String city,
                             String phone, String openingHours, boolean active, MultipartFile imageFile) {
        Store store = storeRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh #" + id));

        if (StringUtils.hasText(name)) {
            store.setName(name.trim());
        }
        if (StringUtils.hasText(address)) {
            store.setAddress(address.trim());
        }
        if (StringUtils.hasText(city)) {
            store.setCity(city.trim());
        }
        if (StringUtils.hasText(phone)) {
            store.setPhone(phone.trim());
        }
        if (StringUtils.hasText(openingHours)) {
            store.setOpeningHours(openingHours.trim());
        }
        store.setActive(active);

        if (imageFile != null && !imageFile.isEmpty()) {
            String oldPublicId = store.getImagePublicId();
            CloudinaryService.UploadResult uploaded = cloudinaryService.uploadImage(imageFile, "stores");
            store.setImageUrl(uploaded.url());
            store.setImagePublicId(uploaded.publicId());
            if (StringUtils.hasText(oldPublicId)) {
                cloudinaryService.deleteImage(oldPublicId);
            }
        }
        return storeRepository.save(store);
    }

    @CacheEvict(value = "activeStores", allEntries = true)
    @Transactional
    public Store toggleActive(Long id) {
        Store store = storeRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh #" + id));
        store.setActive(!store.isActive());
        return storeRepository.save(store);
    }
}
