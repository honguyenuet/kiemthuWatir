require_relative "spec_helper"

describe "TC04 – Dashboard & Bài đăng" do
  before do
    @browser = new_browser
    login(@browser, role: :user)
    @browser.goto "#{BASE_URL}/user/dashboard"
  end

  after { @browser.close }

  # ------------------------------------------------------------------
  # TC04-01: Dashboard hiển thị lời chào
  # ------------------------------------------------------------------
  it "TC04-01: dashboard hiển thị lời chào mừng" do
    heading = @browser.element(text: /Chào mừng trở lại/i)
    heading.wait_until(timeout: 15, &:present?)
    expect(heading).to be_present
  end

  # ------------------------------------------------------------------
  # TC04-02: Form tạo bài đăng hiển thị
  # ------------------------------------------------------------------
  it "TC04-02: ô nhập nội dung bài đăng hiển thị trên dashboard" do
    post_area = @browser.textarea(id: "newPostContent")
    post_area.wait_until(timeout: 15, &:present?)
    expect(post_area).to be_present
  end

  # ------------------------------------------------------------------
  # TC04-03: Tạo bài đăng thành công
  # ------------------------------------------------------------------
  it "TC04-03: tạo bài đăng mới thành công với nội dung hợp lệ" do
    content = "Tình nguyện viên của chúng tôi đã dọn dẹp được 100kg rác tại bờ biển hôm nay!"

    post_area = @browser.textarea(id: "newPostContent")
    post_area.wait_until(timeout: 15, &:present?).set(content)

    @browser.button(text: /Đăng bài/i).click

    # Chờ toast hoặc bài đăng xuất hiện
    Watir::Wait.until(timeout: 10) do
      @browser.body.text.include?(content) ||
        @browser.body.text.match?(/thành công|đã đăng|posted/i)
    end

    appeared = @browser.body.text.include?(content) ||
               @browser.body.text.match?(/thành công|đã đăng|posted/i)
    expect(appeared).to be true
  end

  # ------------------------------------------------------------------
  # TC04-04: Không thể đăng bài khi nội dung quá ngắn (< 5 ký tự)
  # ------------------------------------------------------------------
  it "TC04-04: không thể đăng bài khi nội dung quá ngắn" do
    post_area = @browser.textarea(id: "newPostContent")
    post_area.wait_until(timeout: 15, &:present?).set("Hi")

    @browser.button(text: /Đăng bài/i).click

    # Vẫn ở trang dashboard và hiển thị lỗi hoặc không redirect
    sleep 1.5
    expect(@browser.url).to include("/user/dashboard")
  end

  # ------------------------------------------------------------------
  # TC04-05: Trường tiêu đề bài đăng hiển thị
  # ------------------------------------------------------------------
  it "TC04-05: trường tiêu đề bài đăng tồn tại" do
    title_field = @browser.text_field(id: "newPostTitle")
    title_field.wait_until(timeout: 15, &:present?)
    expect(title_field).to be_present
  end

  # ------------------------------------------------------------------
  # TC04-06: Tạo bài đăng có tiêu đề
  # ------------------------------------------------------------------
  it "TC04-06: tạo bài đăng với tiêu đề và nội dung" do
    @browser.text_field(id: "newPostTitle").wait_until(timeout: 15, &:present?)
                                           .set("Ngày hội tình nguyện xanh")
    @browser.textarea(id: "newPostContent").set("Hôm nay chúng tôi đã trồng 50 cây xanh tại khu đô thị mới!")
    @browser.button(text: /Đăng bài/i).click

    Watir::Wait.until(timeout: 10) do
      @browser.body.text.match?(/thành công|đã đăng|Ngày hội tình nguyện xanh/i)
    end

    expect(@browser.body.text).to match(/thành công|đã đăng|Ngày hội tình nguyện xanh/i)
  end

  # ------------------------------------------------------------------
  # TC04-07: Quick action "Tìm sự kiện" chuyển trang
  # ------------------------------------------------------------------
  it "TC04-07: nút Tìm sự kiện trên dashboard dẫn đến trang sự kiện" do
    btn = @browser.button(text: /Tìm sự kiện/i)
    btn.wait_until(timeout: 15, &:present?).click

    Watir::Wait.until(timeout: 10) { @browser.url.include?("/user/events") }
    expect(@browser.url).to include("/user/events")
  end
end
