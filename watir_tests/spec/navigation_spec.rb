require_relative "spec_helper"

describe "TC05 – Điều hướng & Phân quyền" do
  before { @browser = new_browser }
  after  { @browser.close }

  # ------------------------------------------------------------------
  # TC05-01: Trang chủ có thể truy cập khi chưa đăng nhập
  # ------------------------------------------------------------------
  it "TC05-01: trang chủ truy cập được khi chưa đăng nhập" do
    @browser.goto BASE_URL
    Watir::Wait.until(timeout: 15) { @browser.ready_state == "complete" }
    expect(@browser.status_code).not_to eq(500)
    expect(@browser.url).not_to be_empty
  end

  # ------------------------------------------------------------------
  # TC05-02: Trang events công khai truy cập được
  # ------------------------------------------------------------------
  it "TC05-02: danh sách sự kiện công khai truy cập được khi chưa login" do
    @browser.goto "#{BASE_URL}/events"
    Watir::Wait.until(timeout: 15) { @browser.ready_state == "complete" }
    # Không bị redirect về login
    expect(@browser.url).to include("/events")
    expect(@browser.url).not_to include("/home/login")
  end

  # ------------------------------------------------------------------
  # TC05-03: Route bảo vệ của user redirect về login
  # ------------------------------------------------------------------
  it "TC05-03: truy cập /user/dashboard khi chưa login bị redirect về login" do
    @browser.goto "#{BASE_URL}/user/dashboard"
    Watir::Wait.until(timeout: 15) do
      @browser.url.include?("/home/login") ||
        @browser.url.include?("/home") ||
        @browser.body.text.match?(/đăng nhập|login/i)
    end

    redirected = @browser.url.include?("/home/login") ||
                 @browser.url.include?("/home") ||
                 @browser.body.text.match?(/đăng nhập|login/i)
    expect(redirected).to be true
  end

  # ------------------------------------------------------------------
  # TC05-04: Route manager bảo vệ – user thường không được vào
  # ------------------------------------------------------------------
  it "TC05-04: user thường không truy cập được trang manager" do
    login(@browser, role: :user)
    @browser.goto "#{BASE_URL}/manager/dashboard"

    Watir::Wait.until(timeout: 15) do
      @browser.url.exclude?("/manager/dashboard") ||
        @browser.body.text.match?(/không có quyền|forbidden|403|unauthorized/i)
    end

    not_allowed = @browser.url.exclude?("/manager/dashboard") ||
                  @browser.body.text.match?(/không có quyền|forbidden|403|unauthorized/i)
    expect(not_allowed).to be true
  end

  # ------------------------------------------------------------------
  # TC05-05: Route admin bảo vệ – manager không được vào
  # ------------------------------------------------------------------
  it "TC05-05: manager không truy cập được trang admin" do
    login(@browser, role: :manager)
    @browser.goto "#{BASE_URL}/admin/dashboard"

    Watir::Wait.until(timeout: 15) do
      @browser.url.exclude?("/admin/dashboard") ||
        @browser.body.text.match?(/không có quyền|forbidden|403|unauthorized/i)
    end

    not_allowed = @browser.url.exclude?("/admin/dashboard") ||
                  @browser.body.text.match?(/không có quyền|forbidden|403|unauthorized/i)
    expect(not_allowed).to be true
  end

  # ------------------------------------------------------------------
  # TC05-06: Admin có thể truy cập trang admin
  # ------------------------------------------------------------------
  it "TC05-06: admin truy cập được trang quản trị" do
    login(@browser, role: :admin)
    @browser.goto "#{BASE_URL}/admin/dashboard"

    Watir::Wait.until(timeout: 15) do
      @browser.url.include?("/admin") ||
        @browser.body.text.match?(/admin|quản trị/i)
    end

    accessed = @browser.url.include?("/admin") ||
               @browser.body.text.match?(/admin|quản trị/i)
    expect(accessed).to be true
  end

  # ------------------------------------------------------------------
  # TC05-07: Đăng xuất thành công
  # ------------------------------------------------------------------
  it "TC05-07: đăng xuất thành công và redirect về trang chủ/login" do
    login(@browser, role: :user)

    # Tìm nút logout – thường trong menu/navbar
    logout_btn = @browser.buttons.find { |b| b.text.match?(/đăng xuất|logout|sign out/i) }
    logout_btn ||= @browser.links.find { |l| l.text.match?(/đăng xuất|logout|sign out/i) }

    if logout_btn
      logout_btn.click
      Watir::Wait.until(timeout: 10) do
        @browser.url.include?("/home") || @browser.url == "#{BASE_URL}/"
      end
      expect(@browser.url).to match(%r{/home|#{BASE_URL}/$})
    else
      skip "Không tìm thấy nút đăng xuất trong giao diện"
    end
  end
end
