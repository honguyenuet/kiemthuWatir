require "watir"

BASE_URL = "http://localhost:3000"

# --- Tài khoản test (khớp với dữ liệu seeder của bạn) ---
USERS = {
  admin: { email: "admin@gmail.com", password: "Admin12345" },
  manager: { email: "manager@gmail.com", password: "Manager12345" },
  user: { email: "1@gmail.com", password: "Bao12345" },
}.freeze

# --- Helper module dùng chung cho tất cả spec ---
module TestHelpers
  # Mở browser headless (thêm options: headless nếu cần CI)
  def new_browser(headless: false)
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument("--window-size=1440,900")
    options.add_argument("--headless=new") if headless
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    Watir::Browser.new(:chrome, options: options)
  end

  # Đăng nhập và chờ đến khi redirect thành công
  def login(browser, role: :user)
    cred = USERS[role]
    browser.goto "#{BASE_URL}/home/login"
    browser.text_field(id: "email").wait_until(&:present?).set(cred[:email])
    browser.text_field(id: "password").set(cred[:password])
    browser.button(text: "Đăng nhập").click
    # Chờ URL thay đổi khỏi trang login
    Watir::Wait.until(timeout: 15) { !browser.url.include?("/home/login") }
  end

  # Chờ toast / div thông báo thành công xuất hiện
  def wait_for_toast(browser, pattern, timeout: 8)
    Watir::Wait.until(timeout: timeout) do
      browser.div(text: pattern).present? rescue false
    end
  end
end

RSpec.configure do |config|
  config.include TestHelpers

  config.formatter = :documentation
  config.color = true

  # Chụp màn hình khi test thất bại (tùy chọn)
  config.after(:each) do |example|
    if example.exception && defined?(@browser)
      timestamp = Time.now.strftime("%Y%m%d_%H%M%S")
      name = example.full_description.gsub(/\s+/, "_").gsub(/[^a-zA-Z0-9_]/, "")
      path = File.expand_path("../screenshots/#{timestamp}_#{name}.png", __dir__)
      FileUtils.mkdir_p(File.dirname(path))
      @browser.screenshot.save(path)
      puts "\n  [screenshot saved] #{path}"
    end
  end
end
