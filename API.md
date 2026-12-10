# API Documentation

## Quy ước chung

- API nghiệp vụ dùng prefix `/api/v1` và trả JSON.
- Gửi request body dạng `application/json`; các tham số ghi dưới đây nằm trong object cùng tên, ví dụ `{ "product": { ... } }`.
- Các endpoint cần đăng nhập gọi `authenticate_user!`. Project chưa cài JWT/Bearer token; ứng dụng bật `config.api_only = true` và chưa thêm middleware cookie/session, nên cần cấu hình cơ chế xác thực phù hợp trước khi kỳ vọng đăng nhập Devise bảo vệ API hoạt động xuyên request.
- Các thao tác ghi sản phẩm, thương hiệu và danh mục chỉ dành cho admin theo Pundit policy.
- Lỗi validation thường trả `422`; lỗi không tìm thấy thường trả `404`. Cấu trúc body lỗi thay đổi theo controller và được ghi riêng ở từng endpoint.

## Health check

| Method | Path            | Auth  | Mô tả                        |
| ------ | --------------- | ----- | ---------------------------- |
| `GET`  | `/api/v1/pings` | Không | Kiểm tra API đang hoạt động. |

Response `200`:

```json
{
  "status": "ok",
  "time": "2026-12-08T12:00:00Z"
}
```

## Products

| Method         | Path                   | Auth  | Mô tả                                                    |
| -------------- | ---------------------- | ----- | -------------------------------------------------------- |
| `GET`          | `/api/v1/products`     | Không | Danh sách sản phẩm, thương hiệu, danh mục và phân trang. |
| `GET`          | `/api/v1/products/:id` | Không | Chi tiết sản phẩm; `:id` nhận ID hoặc slug.              |
| `POST`         | `/api/v1/products`     | Admin | Tạo sản phẩm.                                            |
| `PATCH`, `PUT` | `/api/v1/products/:id` | Admin | Cập nhật sản phẩm; `:id` nhận ID hoặc slug.              |
| `DELETE`       | `/api/v1/products/:id` | Admin | Xóa sản phẩm; `:id` nhận ID hoặc slug.                   |

`GET /api/v1/products` nhận query `page` và `per_page`. Response có `products`, `brands`, `categories` và `meta`; `meta` gồm `current_page`, `next_page`, `prev_page`, `total_pages`, `total_count`, `per_page`. Sản phẩm được bổ sung `stock_quantity` và `stock_status` (`coming_soon`, `instock` hoặc `out_of_stock`). Người chưa đăng nhập và customer chỉ thấy sản phẩm active; admin thấy toàn bộ.

Body tạo/cập nhật:

```json
{
  "product": {
    "name": "Mechanical Keyboard",
    "slug": "mechanical-keyboard",
    "sku": "KB-001",
    "description": "Product description",
    "price": 120.0,
    "compare_at_price": 140.0,
    "cost_price": 80.0,
    "status": "active",
    "availability_status": "available",
    "brand_id": 1,
    "category_id": 1
  }
}
```

Các response thành công trả object `product`; tạo mới trả `201`, đọc/cập nhật/xóa trả `200`. Lỗi validation trả `422` với `message` và `error`.

## Brands

| Method         | Path                 | Auth  | Mô tả                       |
| -------------- | -------------------- | ----- | --------------------------- |
| `GET`          | `/api/v1/brands`     | Không | Danh sách thương hiệu.      |
| `GET`          | `/api/v1/brands/:id` | Không | Chi tiết theo ID hoặc slug. |
| `POST`         | `/api/v1/brands`     | Admin | Tạo thương hiệu.            |
| `PATCH`, `PUT` | `/api/v1/brands/:id` | Admin | Cập nhật theo ID hoặc slug. |
| `DELETE`       | `/api/v1/brands/:id` | Admin | Xóa theo ID hoặc slug.      |

Body tạo/cập nhật dùng object `brand`, gồm các trường được chấp nhận `name`, `description`, `logo`, `status`. Response danh sách có `brands`; response chi tiết có `brand`. Tạo mới trả `201`; các thao tác thành công khác trả `200`.

## Categories

| Method         | Path được khai báo       | Auth dự kiến | Trạng thái                                                                                           |
| -------------- | ------------------------ | ------------ | ---------------------------------------------------------------------------------------------------- |
| `GET`          | `/api/v1/categiries`     | Không        | Chưa hoạt động: route trỏ tới `CategiriesController`, controller này không tồn tại.                  |
| `POST`         | `/api/v1/categiries`     | Admin        | Chưa hoạt động: route/controller không khớp.                                                         |
| `PATCH`, `PUT` | `/api/v1/categiries/:id` | Admin        | Chưa hoạt động: route/controller không khớp; action tìm bản ghi dùng biến `id` chưa được định nghĩa. |
| `DELETE`       | `/api/v1/categiries/:id` | Admin        | Chưa hoạt động: route/controller không khớp; action tìm bản ghi dùng biến `id` chưa được định nghĩa. |

Tên route hiện bị viết sai thành `categiries`; không có route `/api/v1/categories` và cũng không có endpoint `show` cho danh mục. Controller `CategoriesController` cho thấy body dự kiến gồm `category` (`name`, `description`, `status`) và `category_attribute` (`name`, `label`, `data_type`, `unit`, `is_required`, `is_filterable`), nhưng các endpoint trên chưa thể dùng ổn định cho đến khi sửa route và controller.

## Product specifications

| Method         | Path                                 | Auth theo controller                       | Mô tả                   |
| -------------- | ------------------------------------ | ------------------------------------------ | ----------------------- |
| `POST`         | `/api/v1/product_specifications`     | Chưa được bảo vệ bằng `authenticate_user!` | Tạo specification.      |
| `PATCH`, `PUT` | `/api/v1/product_specifications/:id` | Chưa được bảo vệ bằng `authenticate_user!` | Cập nhật specification. |
| `DELETE`       | `/api/v1/product_specifications/:id` | Chưa được bảo vệ bằng `authenticate_user!` | Xóa specification.      |

Body tạo/cập nhật dùng object `product_specification`, với `product_id`, `category_attribute_id`, `value_string` và `value_number`. Response thành công trả `product_specification`. Các route đang mount, nhưng controller hiện dùng biến `id` chưa định nghĩa khi tìm record; policy cũng khai báo `create`, `update`, `destroy` thay vì các predicate Pundit `create?`, `update?`, `destroy?`. Do đó cần sửa implementation trước khi dựa vào các thao tác này.

## Cart và cart items

| Method         | Path                     | Auth      | Mô tả                                                                                |
| -------------- | ------------------------ | --------- | ------------------------------------------------------------------------------------ |
| `GET`          | `/api/v1/cart`           | Đăng nhập | Lấy giỏ hàng hiện tại; tự tạo cart nếu chưa có.                                      |
| `POST`         | `/api/v1/cart_items`     | Đăng nhập | Thêm sản phẩm vào giỏ; nếu đã có sản phẩm thì cộng thêm số lượng.                    |
| `PATCH`, `PUT` | `/api/v1/cart_items/:id` | Đăng nhập | Đặt lại số lượng item trong cart của user hiện tại.                                  |
| `DELETE`       | `/api/v1/cart_items/:id` | Đăng nhập | Route được khai báo nhưng controller chưa có action `destroy`; hiện không dùng được. |

Body thêm item:

```json
{
  "cart_item": {
    "product_id": 1,
    "quantity": 2
  }
}
```

Body cập nhật item dùng cùng object `cart_item`; trường `quantity` là số lượng mới. `GET /api/v1/cart` trả `cart` cùng `cart_items` (mỗi item có `id`, `product_id`, `quantity` và product có `id`, `name`, `price`). Thêm mới trả `201`, tăng số lượng item có sẵn trả `200`; cập nhật trả `200`. Sản phẩm không tồn tại trả `404`; số lượng thêm không phải số nguyên dương trả `422`.

## Orders

| Method | Path             | Auth      | Mô tả                                    |
| ------ | ---------------- | --------- | ---------------------------------------- |
| `POST` | `/api/v1/orders` | Đăng nhập | Checkout toàn bộ cart của user hiện tại. |

Body:

```json
{
  "order": {
    "address_id": 1
  }
}
```

Checkout yêu cầu cart có item, địa chỉ thuộc user đang đăng nhập, sản phẩm active và available, cùng tồn kho đủ. Khi thành công, tồn kho được trừ, cart được xóa và response `201` trả `order` kèm `order_items`. Cart/địa chỉ không tồn tại trả `404`; cart rỗng, thiếu tồn kho hoặc sản phẩm không khả dụng trả `422` với `error`.

## Addresses

| Method | Path                  | Auth      | Mô tả                                      |
| ------ | --------------------- | --------- | ------------------------------------------ |
| `GET`  | `/api/v1/addresses`   | Đăng nhập | Danh sách địa chỉ của user hiện tại.       |
| `GET`  | `/api/v1/addresses/:id` | Đăng nhập | Chi tiết địa chỉ thuộc user hiện tại.      |
| `POST` | `/api/v1/addresses`   | Đăng nhập | Tạo địa chỉ gắn với user hiện tại.         |
| `PATCH`, `PUT` | `/api/v1/addresses/:id` | Đăng nhập | Cập nhật địa chỉ thuộc user hiện tại. |

Danh sách trả `{ "addresses": [...] }`, chỉ gồm địa chỉ thuộc user đang đăng nhập; địa chỉ mặc định được xếp trước. Body tạo địa chỉ:

```json
{
  "address": {
    "full_name": "Recipient Name",
    "phone": "+84901234567",
    "street_line_1": "12 Example Street",
    "ward": "Central Ward",
    "city": "Ho Chi Minh City",
    "is_default": true
  }
}
```

Chi tiết và cập nhật chỉ truy cập địa chỉ thuộc user đang đăng nhập; địa chỉ ngoài scope trả `404`. Tạo thành công trả `201`, đọc/cập nhật thành công trả `200`, validation lỗi trả `422`. Route `destroy` hiện chưa được mount.

## Devise authentication routes

`devise_for :users` sinh các route sau ở root (không nằm dưới `/api/v1`):

| Method         | Path                   | Chức năng                                                                   |
| -------------- | ---------------------- | --------------------------------------------------------------------------- |
| `GET`          | `/users/sign_in`       | Form đăng nhập.                                                             |
| `POST`         | `/users`               | Đăng ký. `user` cho phép thêm `full_name`, `phone` ngoài các trường Devise. |
| `POST`         | `/users/sign_in`       | Đăng nhập.                                                                  |
| `DELETE`       | `/users/sign_out`      | Đăng xuất.                                                                  |
| `GET`          | `/users/password/new`  | Form yêu cầu reset mật khẩu.                                                |
| `GET`          | `/users/password/edit` | Form đặt mật khẩu mới.                                                      |
| `POST`         | `/users/password`      | Yêu cầu reset mật khẩu.                                                     |
| `PUT`, `PATCH` | `/users/password`      | Cập nhật mật khẩu sau reset.                                                |
| `GET`          | `/users/cancel`        | Route hủy đăng ký của Devise.                                               |
| `GET`          | `/users/sign_up`       | Form đăng ký.                                                               |
| `GET`          | `/users/edit`          | Form chỉnh sửa tài khoản.                                                   |
| `PUT`, `PATCH` | `/users`               | Cập nhật tài khoản; `user` cho phép `full_name`, `phone`.                   |
| `DELETE`       | `/users`               | Xóa tài khoản.                                                              |

Project chưa định nghĩa controller Devise tùy chỉnh hoặc contract JSON riêng, nên định dạng response của các route này phụ thuộc Devise mặc định; không nên xem chúng là bearer-token API. Lưu ý app đang ở chế độ API-only và chưa cấu hình middleware session/cookie.

## Active Storage routes

Rails cũng mount các route hạ tầng Active Storage sau để upload/truy xuất file; đây không phải endpoint nghiệp vụ của `/api/v1`:

| Method | Path                                                                                      |
| ------ | ----------------------------------------------------------------------------------------- |
| `POST` | `/rails/active_storage/direct_uploads`                                                    |
| `PUT`  | `/rails/active_storage/disk/:encoded_token`                                               |
| `GET`  | `/rails/active_storage/disk/:encoded_key/*filename`                                       |
| `GET`  | `/rails/active_storage/blobs/redirect/:signed_id/*filename`                               |
| `GET`  | `/rails/active_storage/blobs/proxy/:signed_id/*filename`                                  |
| `GET`  | `/rails/active_storage/blobs/:signed_id/*filename`                                        |
| `GET`  | `/rails/active_storage/representations/redirect/:signed_blob_id/:variation_key/*filename` |
| `GET`  | `/rails/active_storage/representations/proxy/:signed_blob_id/:variation_key/*filename`    |
| `GET`  | `/rails/active_storage/representations/:signed_blob_id/:variation_key/*filename`          |
