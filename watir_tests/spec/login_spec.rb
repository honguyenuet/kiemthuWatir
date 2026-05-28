require_relative "spec_helper"

describe "TC01 – Đăng nhập" do
  before { @browser = new_browser }
  after  { @browser.close }

  # ------------------------------------------------------------------
  # TC01-01: Đăng nhập thành công với tài khoản user thường
  # ------------------------------------------------------------------
  it "TC01-01: đăng nhập thành công với user hợp lệ" do
    @browser.goto "#{BASE_URL}/home/login"

    @browser.text_field(id: "email").wait_until(&:present?).set(USERS[:user][:email])
    @browser.text_field(id: "password").set(USERS[:user][:password])
    @browser.button(text: "Đăng nhập").click

    # Sau khi login, phải redirect ra khỏi trang /home/login
    Watir::Wait.until(timeout: 15) { !@browser.url.include?("/home/login") }
    expect(@browser.url).not_to include("/home/login")
  end

  # ------------------------------------------------------------------
  # TC01-02: Đăng nhập thành công với tài khoản manager
  # ------------------------------------------------------------------
  it "TC01-02: manager được redirect đúng sau khi đăng nhập" do
    @browser.goto "#{BASE_URL}/home/login"

    @browser.text_field(id: "email").wait_until(&:present?).set(USERS[:manager][:email])
    @browser.text_field(id: "password").set(USERS[:manager][:password])
    @browser.button(text: "Đăng nhập").click

    Watir::Wait.until(timeout: 15) { !@browser.url.include?("/home/login") }
    # Manager phải được redirect vào /manager/*
    expect(@browser.url).to include("/manager")
  end

  # ------------------------------------------------------------------
  # TC01-03: Đăng nhập thất bại – sai mật khẩu
  # ------------------------------------------------------------------
  it "TC01-03: hiển thị thông báo lỗi khi sai mật khẩu" do
    @browser.goto "#{BASE_URL}/home/login"

    @browser.text_field(id: "email").wait_until(&:present?).set(USERS[:user][:email])
    @browser.text_field(id: "password").set("sai_mat_khau_xyz")
    @browser.button(text: "Đăng nhập").click

    # Vẫn ở trang login hoặc xuất hiện thông báo lỗi
    Watir::Wait.until(timeout: 8) do
      @browser.url.include?("/home/login") ||
        @browser.body.text.match?(/sai|lỗi|không đúng|invalid|error/i)
    end

    on_login_page = @browser.url.include?("/home/login")
    has_error_msg = @browser.body.text.match?(/sai|lỗi|không đúng|invalid|error/i)
    expect(on_login_page || has_error_msg).to be true
  end

  # ------------------------------------------------------------------
  # TC01-04: Đăng nhập thất bại – email không tồn tại
  # ------------------------------------------------------------------
  it "TC01-04: hiển thị lỗi khi email không tồn tại trong hệ thống" do
    @browser.goto "#{BASE_URL}/home/login"

    @browser.text_field(id: "email").wait_until(&:present?).set("khong_ton_tai_#{rand(9999)}@test.vn")
    @browser.text_field(id: "password").set("bat_ky_mat_khau")
    @browser.button(text: "Đăng nhập").click

    Watir::Wait.until(timeout: 8) do
      @browser.url.include?("/home/login") ||
        @browser.body.text.match?(/không tồn tại|not found|invalid|error/i)
    end

    expect(@browser.url).to include("/home/login")
      .or(include("not found").or(include("invalid")))
  end

  # ------------------------------------------------------------------
  # TC01-05: Validation form – bỏ trống email
  # ------------------------------------------------------------------
  it "TC01-05: không thể submit khi bỏ trống email" do
    @browser.goto "#{BASE_URL}/home/login"

    email_field = @browser.text_field(id: "email")
    email_field.wait_until(&:present?)
    # Để trống email, chỉ điền password
    @browser.text_field(id: "password").set("bat_ky")
    @browser.button(text: "Đăng nhập").click

    # Vẫn ở trang login (browser validation hoặc JS validation)
    sleep 1
    expect(@browser.url).to include("/home/login")
  end

  # ------------------------------------------------------------------
  # TC01-06: Có link chuyển đến trang đăng ký
  # ------------------------------------------------------------------
  it "TC01-06: trang login có link chuyển sang đăng ký" do
    @browser.goto "#{BASE_URL}/home/login"

    link = @browser.link(text: /Đăng ký ngay/i)
    link.wait_until(&:present?)
    link.click

    Watir::Wait.until(timeout: 10) { @browser.url.include?("/home/register") }
    expect(@browser.url).to include("/home/register")
  end

  # ------------------------------------------------------------------
  # TC01-07: Chức năng "Ghi nhớ đăng nhập" hiển thị
  # ------------------------------------------------------------------
  it "TC01-07: checkbox Ghi nhớ đăng nhập tồn tại trên trang" do
    @browser.goto "#{BASE_URL}/home/login"

    remember_me = @browser.checkbox(id: "rememberMe")
    remember_me.wait_until(&:present?)
    expect(remember_me).to be_present
  end
end
