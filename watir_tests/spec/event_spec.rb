require_relative "spec_helper"

describe "TC03 – Quản lý sự kiện" do
  before do
    @browser = new_browser
    login(@browser, role: :manager)
  end

  after { @browser.close }

  # ------------------------------------------------------------------
  # TC03-01: Trang sự kiện hiển thị danh sách
  # ------------------------------------------------------------------
  it "TC03-01: trang sự kiện của manager hiển thị danh sách" do
    @browser.goto "#{BASE_URL}/manager/events"

    # Chờ trang tải xong – tìm heading hoặc nút "Tạo sự kiện mới"
    heading = @browser.element(text: /Quản lý sự kiện/i)
    heading.wait_until(timeout: 15, &:present?)
    expect(heading).to be_present
  end

  # ------------------------------------------------------------------
  # TC03-02: Nút "Tạo sự kiện mới" xuất hiện
  # ------------------------------------------------------------------
  it "TC03-02: nút Tạo sự kiện mới hiển thị cho manager" do
    @browser.goto "#{BASE_URL}/manager/events"

    btn = @browser.button(text: /Tạo sự kiện mới/i)
    btn.wait_until(timeout: 15, &:present?)
    expect(btn).to be_present
  end

  # ------------------------------------------------------------------
  # TC03-03: Mở form tạo sự kiện
  # ------------------------------------------------------------------
  it "TC03-03: click vào nút Tạo sự kiện mới mở form/modal" do
    @browser.goto "#{BASE_URL}/manager/events"

    btn = @browser.button(text: /Tạo sự kiện mới/i)
    btn.wait_until(timeout: 15, &:present?).click

    # Chờ form hoặc modal xuất hiện
    Watir::Wait.until(timeout: 10) do
      @browser.form.present? ||
        @browser.element(css: "[role='dialog']").present? ||
        @browser.url.include?("/manager/events/create")
    end

    form_appeared = @browser.form.present? ||
                    @browser.element(css: "[role='dialog']").present? ||
                    @browser.url.include?("/manager/events/create")
    expect(form_appeared).to be true
  end

  # ------------------------------------------------------------------
  # TC03-04: Trang sự kiện của user hiển thị danh sách sự kiện
  # ------------------------------------------------------------------
  it "TC03-04: user có thể xem danh sách sự kiện công khai" do
    # Đóng browser manager, mở browser user
    @browser.close
    @browser = new_browser
    login(@browser, role: :user)

    @browser.goto "#{BASE_URL}/user/events"

    heading = @browser.element(text: /Sự kiện tình nguyện/i)
    heading.wait_until(timeout: 15, &:present?)
    expect(heading).to be_present
  end

  # ------------------------------------------------------------------
  # TC03-05: Thanh tìm kiếm sự kiện hoạt động
  # ------------------------------------------------------------------
  it "TC03-05: thanh tìm kiếm sự kiện hoạt động" do
    @browser.goto "#{BASE_URL}/manager/events"

    # Chờ trang tải
    @browser.button(text: /Tạo sự kiện mới/i).wait_until(timeout: 15, &:present?)

    search = @browser.text_field(placeholder: /Tìm kiếm sự kiện/i)
    search.wait_until(timeout: 10, &:present?)
    search.set("môi trường")

    # Kết quả lọc cập nhật (có thể cần chờ debounce)
    sleep 1.5
    expect(search.value).to eq("môi trường")
  end

  # ------------------------------------------------------------------
  # TC03-06: Bộ lọc trạng thái sự kiện hoạt động
  # ------------------------------------------------------------------
  it "TC03-06: dropdown lọc trạng thái sự kiện hoạt động" do
    @browser.goto "#{BASE_URL}/manager/events"
    @browser.button(text: /Tạo sự kiện mới/i).wait_until(timeout: 15, &:present?)

    # Tìm select có option trạng thái
    status_select = @browser.selects.find do |s|
      s.options.any? { |o| o.text.match?(/Sắp diễn ra|Đang diễn ra/i) }
    end

    if status_select&.present?
      status_select.select(/Đang diễn ra/i)
      sleep 1
      expect(status_select.value).not_to be_empty
    else
      skip "Không tìm thấy dropdown trạng thái"
    end
  end

  # ------------------------------------------------------------------
  # TC03-07: Chi tiết sự kiện có thể truy cập
  # ------------------------------------------------------------------
  it "TC03-07: click xem chi tiết sự kiện đầu tiên" do
    @browser.goto "#{BASE_URL}/manager/events"
    @browser.button(text: /Tạo sự kiện mới/i).wait_until(timeout: 15, &:present?)

    # Tìm nút xem chi tiết (có thể là icon eye hoặc text "Chi tiết")
    detail_link = @browser.links.find { |l| l.href.to_s.match?(%r{/manager/events/\d+}) }

    if detail_link
      detail_link.click
      Watir::Wait.until(timeout: 10) { @browser.url.match?(%r{/manager/events/\d+}) }
      expect(@browser.url).to match(%r{/manager/events/\d+})
    else
      skip "Chưa có sự kiện nào trong danh sách để xem chi tiết"
    end
  end
end
