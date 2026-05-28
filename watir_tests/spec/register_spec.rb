require_relative "spec_helper"

describe "TC02 – Đăng ký tài khoản" do
  before { @browser = new_browser }
  after  { @browser.close }

  # Helper tạo email ngẫu nhiên để tránh trùng
  def random_email
    "test_#{rand(100_000)}@volunteer.vn"
  end

  # ------------------------------------------------------------------
  # TC02-01: Form đăng ký hiển thị đủ các trường bắt buộc
  # ------------------------------------------------------------------
  it "TC02-01: form đăng ký có đủ các trường bắt buộc" do
    @browser.goto "#{BASE_URL}/home/register"

    %w[username email password confirmPassword address phone address_card].each do |field_id|
      field = @browser.text_field(id: field_id)
      field.wait_until(&:present?) if field_id == "username"
      expect(field).to be_present, "Trường ##{field_id} không tồn tại"
    end
  end

  # ------------------------------------------------------------------
  # TC02-02: Đăng ký thành công với dữ liệu hợp lệ
  # ------------------------------------------------------------------
  it "TC02-02: đăng ký thành công với dữ liệu đầy đủ và hợp lệ" do
    @browser.goto "#{BASE_URL}/home/register"

    @browser.text_field(id: "username").wait_until(&:present?).set("Nguyen Van A")
    @browser.text_field(id: "email").set(random_email)
    @browser.text_field(id: "password").set("Matkhau@123")
    @browser.text_field(id: "confirmPassword").set("Matkhau@123")
    @browser.text_field(id: "address").set("123 Đường Lê Lợi, TP.HCM")
    @browser.text_field(id: "phone").set("0901234567")
    @browser.text_field(id: "address_card").set("012345678901")

    agree_checkbox = @browser.checkbox(id: "agreeTerms")
    agree_checkbox.set(true) unless agree_checkbox.set?

    @browser.button(text: /Tạo tài khoản/i).click

    # Sau đăng ký thành công: redirect hoặc thông báo thành công
    Watir::Wait.until(timeout: 15) do
      !@browser.url.include?("/home/register") ||
        @browser.body.text.match?(/thành công|xác nhận|verify|success/i)
    end

    success = !@browser.url.include?("/home/register") ||
              @browser.body.text.match?(/thành công|xác nhận|verify|success/i)
    expect(success).to be true
  end

  # ------------------------------------------------------------------
  # TC02-03: Lỗi khi password và confirmPassword không khớp
  # ------------------------------------------------------------------
  it "TC02-03: hiển thị lỗi khi xác nhận mật khẩu không khớp" do
    @browser.goto "#{BASE_URL}/home/register"

    @browser.text_field(id: "username").wait_until(&:present?).set("Nguyen Thi B")
    @browser.text_field(id: "email").set(random_email)
    @browser.text_field(id: "password").set("Matkhau@123")
    @browser.text_field(id: "confirmPassword").set("KhacNhau@456")
    @browser.text_field(id: "address").set("456 Nguyễn Huệ")
    @browser.text_field(id: "phone").set("0912345678")
    @browser.text_field(id: "address_card").set("098765432100")

    @browser.checkbox(id: "agreeTerms").set(true)
    @browser.button(text: /Tạo tài khoản/i).click

    Watir::Wait.until(timeout: 8) do
      @browser.body.text.match?(/không khớp|mismatch|match|confirm/i) ||
        @browser.url.include?("/home/register")
    end

    expect(@browser.url).to include("/home/register")
  end

  # ------------------------------------------------------------------
  # TC02-04: Không thể đăng ký khi bỏ trống trường bắt buộc
  # ------------------------------------------------------------------
  it "TC02-04: không thể submit khi bỏ trống username" do
    @browser.goto "#{BASE_URL}/home/register"

    # Bỏ trống username, điền các trường khác
    @browser.text_field(id: "username").wait_until(&:present?).set("")
    @browser.text_field(id: "email").set(random_email)
    @browser.text_field(id: "password").set("Matkhau@123")
    @browser.text_field(id: "confirmPassword").set("Matkhau@123")

    @browser.button(text: /Tạo tài khoản/i).click

    sleep 1
    expect(@browser.url).to include("/home/register")
  end

  # ------------------------------------------------------------------
  # TC02-05: Checkbox điều khoản phải được tick mới đăng ký được
  # ------------------------------------------------------------------
  it "TC02-05: không thể submit khi chưa đồng ý điều khoản" do
    @browser.goto "#{BASE_URL}/home/register"

    @browser.text_field(id: "username").wait_until(&:present?).set("Tran Van C")
    @browser.text_field(id: "email").set(random_email)
    @browser.text_field(id: "password").set("Matkhau@123")
    @browser.text_field(id: "confirmPassword").set("Matkhau@123")
    @browser.text_field(id: "address").set("789 Trần Phú")
    @browser.text_field(id: "phone").set("0923456789")
    @browser.text_field(id: "address_card").set("111222333444")

    # KHÔNG tick checkbox
    agree = @browser.checkbox(id: "agreeTerms")
    agree.clear if agree.set?

    @browser.button(text: /Tạo tài khoản/i).click

    sleep 1
    expect(@browser.url).to include("/home/register")
  end

  # ------------------------------------------------------------------
  # TC02-06: Có link quay về trang đăng nhập
  # ------------------------------------------------------------------
  it "TC02-06: trang đăng ký có link quay về trang đăng nhập" do
    @browser.goto "#{BASE_URL}/home/register"

    link = @browser.link(text: /Đăng nhập ngay/i)
    link.wait_until(&:present?)
    link.click

    Watir::Wait.until(timeout: 10) { @browser.url.include?("/home/login") }
    expect(@browser.url).to include("/home/login")
  end
end
