# Ước lượng nỗ lực và thời gian thực hiện (Effort Estimation)

> Các con số dưới đây là **khoảng ước lượng (min – max giờ công)** cho 1 Senior Full-stack Developer (hoặc AI Coding Agent có người review) và 1 QA Engineer. Không cam kết số giờ cứng ở các hạng mục còn điểm `NEEDS INVESTIGATION` (tồn kho biến thể DB ở `TASK-001`, xử lý ảnh nguồn sạch ở `TASK-007`).

## 1. Bảng ước lượng chi tiết theo từng Task

| Task ID | Phase | Priority | Phân tích (h) | Triển khai Dev (h) | Kiểm thử QA (h) | Tổng Effort (h) | Độ khó | Rủi ro |
|---|---|---|---:|---:|---:|---:|---|---|
| `TASK-000` | Phase 0 | Nền | 0.5 | 0.5 | 0.5 | **1.5** | Thấp | Thấp |
| `TASK-001` | Phase 1 | P0 | 1.0–1.5 | 2.0–4.0 | 1.0–1.5 | **4.0–7.0** | Trung bình | Trung bình |
| `TASK-002` | Phase 1 | P0 | 0.25 | 0.5 | 0.5 | **1.25** | Thấp | Thấp |
| `TASK-003` | Phase 1 | P0 | 0.25 | 0.25 | 0.5 | **1.0** | Thấp | Thấp |
| `TASK-004` | Phase 1 | P1 | 0.5–1.0 | 0.5–1.5 | 1.0 | **2.0–3.5** | Trung bình | Cao |
| `TASK-005` | Phase 1 | P1 | 0.25 | 0.5–1.0 | 0.5 | **1.25–1.75** | Thấp | Thấp |
| `TASK-006` | Phase 1 | P1 | 0.25 | 0.5–1.0 | 0.5 | **1.25–1.75** | Thấp | Thấp |
| `TASK-007` | Phase 1 | P1 | 0.5 | 1.0–2.0 | 0.5 | **2.0–3.0** | Thấp | Thấp |
| `TASK-008` | Phase 1 | P1 | 0.25 | 0.75–1.25 | 0.5 | **1.5–2.0** | Thấp | Thấp |
| `TASK-009` | Phase 2 | P2 | 0.5 | 1.5–2.5 | 1.0 | **3.0–4.0** | Trung bình | Trung bình |
| `TASK-010` | Phase 2 | P2 | 0.25 | 0.5 | 0.5 | **1.25** | Thấp | Thấp |
| `TASK-011` | Phase 2 | P2 | 0.25 | 0.5–1.0 | 0.5 | **1.25–1.75** | Thấp | Thấp |
| `TASK-012` | Phase 2 | P2 | 0.5–1.0 | 2.0–3.5 | 1.0–1.5 | **3.5–6.0** | Trung bình | Trung bình |
| `TASK-013` | Phase 2 | P2 | 0.5 | 2.0–3.0 | 1.0 | **3.5–4.5** | Trung bình | Thấp |
| `TASK-014` | Phase 3 | P2 | 0.25 | 0.5 | 0.5 | **1.25** | Thấp | Thấp |
| `TASK-015` | Phase 3 | P2/P3 | 0.25 | 0.75–1.25 | 0.5 | **1.5–2.0** | Thấp | Thấp |
| `TASK-016` | Phase 3 | P2 | 0.5–1.0 | 2.5–4.0 | 1.5 | **4.5–6.5** | Trung bình | Trung bình |
| `TASK-017` | Phase 3 | P3 | 0.5 | 1.5–2.5 | 1.0 | **3.0–4.0** | Thấp | Thấp |
| `TASK-018` | Phase 4 | P1 | 1.0–1.5 | 3.0–5.0 | 1.5–2.0 | **5.5–8.5** | Cao | Trung bình |
| `TASK-019` | Phase 4 | P3 | 0.5 | 1.0–2.0 | 0.5 | **2.0–3.0** | Thấp | Thấp |
| `TASK-020` | Phase 5 | Cổng | 0.5 | 0.5–1.0 | 3.0–4.5 | **4.0–6.0** | Trung bình | Thấp |

## 2. Tổng hợp Effort theo vai trò

| Vai trò | Khoảng giờ công ước tính | Ghi chú |
|---|---:|---|
| **Developer Effort** (Phân tích + Triển khai + Unit Test) | **31.0 – 50.0 giờ** | Giảm ~35% thời gian lịch nếu chạy 2–3 luồng song song |
| **QA Effort** (Kiểm thử chức năng, Responsive, Lighthouse, Regression) | **18.0 – 21.5 giờ** | Bao gồm kiểm thử lại 9 viewport và Staging E2E |
| **Deployment & Release Effort** (Build image, Staging smoke, Production cutover, Monitoring) | **2.0 – 4.0 giờ** | Bao gồm kiểm tra rollback trước cutover |
| **Tổng Effort dự án** | **51.0 – 75.5 giờ công** | |

## 3. Thời gian lịch dự kiến (Total Calendar Duration)

- **Chế độ 1 Developer + 1 QA (tuần tự theo đợt)**: **7 – 10 ngày làm việc** (khoảng 1.5 – 2 tuần).
  - Trong đó **Đợt vá nóng P0 + P1** (`TASK-000` đến `TASK-008`, chưa tính tối ưu ảnh sâu `TASK-018`): **2 – 3 ngày làm việc**.
- **Chế độ song song (2–3 Coding Agent / Dev chia theo 4 Lane + 1 QA)**: **4 – 6 ngày làm việc** (khoảng 1 tuần).
