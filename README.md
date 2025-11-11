# Thống kê Giải Đặc Biệt Miền Bắc (Flask)

Website nhỏ để thống kê giải đặc biệt (5 chữ số) xổ số miền Bắc:
- Tần suất 2 số cuối (đề) và 3 số cuối
- Khoảng cách (gap) giữa các lần về của từng số (2 số cuối)
- Thống kê theo tháng
- Trang chi tiết từng số 2 số cuối
- API JSON đơn giản để dùng với front-end khác

> Lưu ý: Mã này *không tự động crawl* vì cần tuân thủ điều khoản của website nguồn.
> Bạn có thể nhập dữ liệu bằng file CSV hoặc thêm một script crawl riêng (hãy kiểm tra `robots.txt` và TOS trước khi dùng).

## Chạy nhanh (local)

```bash
python -m venv .venv
source .venv/bin/activate  # Windows: .venv\Scripts\activate
pip install -r requirements.txt

# Tạo DB từ CSV mẫu (data/sample_mb.csv)
python app/import_csv.py data/sample_mb.csv

# Chạy server
export FLASK_APP=app/app.py
flask run  # http://127.0.0.1:5000
```

## Định dạng CSV

File CSV gồm 2 cột: `date,special`

- `date`: YYYY-MM-DD
- `special`: chuỗi 5 chữ số (ví dụ 51234)

Ví dụ có sẵn: `data/sample_mb.csv`

## Các trang

- `/` – Trang tổng quan, kết quả mới nhất, quick stats
- `/frequency` – Biểu đồ tần suất 2 số cuối và 3 số cuối
- `/gaps` – Khoảng cách giữa các lần về của 2 số cuối
- `/monthly` – Thống kê theo tháng
- `/number/<last2>` – Trang chi tiết cho 2 số cuối, ví dụ `/number/68`

## API (JSON)

- `/api/frequency/last2`
- `/api/frequency/last3`
- `/api/monthly`
- `/api/gaps/last2`

## Thêm dữ liệu mới

Bạn có thể append dữ liệu vào CSV và chạy lại importer. Importer sẽ bỏ qua ngày đã có.

```bash
python app/import_csv.py data/your_new_data.csv
```

## Gợi ý crawler (tự viết)

Nếu bạn muốn tự động hoá: tạo script tách biệt, đọc kết quả ngày (khoảng 18:30–19:30 ICT).
Nhớ kiểm tra TOS và robots.txt của website nguồn. Tạo cache và retry hợp lý.


## Thu thập dữ liệu từ xosothantai.mobi

> Vui lòng **tôn trọng robots.txt/TOS** của trang nguồn. Script này chỉ đọc một vài trang công khai (`xsmb-30-ngay`, `đặc biệt theo tháng`).

Cài thêm thư viện:
```
pip install -r requirements.txt
```

Chạy fetcher (ghi vào `sqlite` nếu ngày đó chưa có):
```
python -c "from app.fetch_xosothantai import main; main()"
```

## Thống kê chạm / đầu / đuôi / tổng

- Trang: `/pattern`
- API: `/api/cham`, `/api/dau-duoi`, `/api/tong`
- Định nghĩa:
  - **Chạm d**: ngày có 2 số cuối chứa chữ số *d* (ví dụ 68 chạm 6 và 8).
  - **Đầu/Đuôi**: hàng chục/hàng đơn vị của 2 số cuối.
  - **Tổng**: (đầu + đuôi) mod 10.


## Chạy nhanh 1-click

### Windows
- Nháy đúp **run_web.bat** (tự tạo venv, cài lib, chạy web)
- Tuỳ chọn: **run_fetch_then_web.bat** (lấy dữ liệu thật từ xosothantai.mobi rồi chạy web)

### macOS / Linux
```bash
./run_web.sh
# hoặc
./run_fetch_then_web.sh
```
Sau đó mở trình duyệt: http://127.0.0.1:5000

### Docker (tuỳ chọn)
```bash
docker build -t mb-lotto-stats .
docker run --rm -p 5000:5000 mb-lotto-stats
# hoặc
docker compose up --build
```


## Triển khai lên cloud (Render / Railway / Fly.io / Heroku-styled)

- **Render:** dùng `render.yaml` (xem `deploy/RENDER.md`)
- **Railway:** dùng `railway.json` (xem `deploy/RAILWAY.md`)
- **Fly.io:** dùng `fly.toml` + `Dockerfile` (xem `deploy/FLYIO.md`)
- **Procfile:** tương thích Heroku/Scalingo

> Sản xuất nên chuyển SQLite → Postgres. Sửa `app/db.py` thành URL Postgres, ví dụ:
> `engine = create_engine(os.getenv("DATABASE_URL"), ...)`


## Deploy gợi ý (mình khuyên dùng Render)

1. Đưa mã lên GitHub (tất cả file trong thư mục).
2. Vào Render → **New → Blueprint** → chọn repo của bạn.
3. Đợi build xong. Render sẽ tạo biến `ADMIN_TOKEN` tự động (nếu dùng `render.yaml` này).
4. Mở URL app (ví dụ `https://mb-lotto-stats.onrender.com`).

### Nạp dữ liệu sau khi deploy
- Mở trình duyệt:
  `https://<domain>/admin/fetch?token=<ADMIN_TOKEN>` (method POST; trong trình duyệt bạn có thể dùng công cụ như Hoppscotch/Thunder Client hoặc curl)
- Hoặc dùng curl:
  ```bash
  curl -X POST "https://<domain>/admin/fetch?token=YOUR_TOKEN"
  ```

> Xem `Settings → Env Vars` trong Render để copy `ADMIN_TOKEN` và (tuỳ chọn) `DATABASE_URL` nếu gắn Postgres.
> Nếu không đặt Postgres, app dùng **SQLite** (dữ liệu sẽ reset khi redeploy). Để bền vững, dùng Postgres.

### Endpoint kiểm tra
- `/health` → trả về `{ ok: true }`
