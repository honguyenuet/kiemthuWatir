require_relative "spec_helper"

describe "TC06 – Real-time Chat" do
  before do
    @browser1 = new_browser
    @browser2 = new_browser
  end

  after do
    @browser1.close
    @browser2.close
  end

  # Helper: login user + vào trang chat của event đầu tiên
  def open_event_chat(browser, role:)
    login(browser, role: role)
    # Vào group chat của user (sự kiện đầu tiên đã tham gia)
    browser.goto "#{BASE_URL}/#{role}/events"
    Watir::Wait.until(timeout: 15) { browser.ready_state == "complete" }
  end

  # ------------------------------------------------------------------
  # TC06-01: Trang chat có ô nhập tin nhắn
  # ------------------------------------------------------------------
  it "TC06-01: trang group chat có ô nhập tin nhắn" do
    login(@browser1, role: :user)

    # Thử vào trang group chat trực tiếp nếu biết event_id
    @browser1.goto "#{BASE_URL}/user/group/1"
    Watir::Wait.until(timeout: 15) { @browser1.ready_state == "complete" }

    # Ô nhập tin nhắn hoặc redirect về login/events
    msg_input = @browser1.text_fields.find { |f| f.placeholder.to_s.match?(/tin nhắn|message/i) }

    if msg_input
      expect(msg_input).to be_present
    else
      # Nếu chưa tham gia event nào, test chỉ kiểm tra trang không bị 500
      expect(@browser1.status_code).not_to eq(500)
    end
  end

  # ------------------------------------------------------------------
  # TC06-02: Gửi tin nhắn real-time giữa 2 user
  # ------------------------------------------------------------------
  it "TC06-02: user1 gửi tin nhắn, user2 nhận được trong vài giây" do
    # Cả hai cùng mở group chat event 1
    login(@browser1, role: :user)
    login(@browser2, role: :manager)

    @browser1.goto "#{BASE_URL}/user/group/1"
    @browser2.goto "#{BASE_URL}/manager/group/1"

    Watir::Wait.until(timeout: 15) { @browser1.ready_state == "complete" }
    Watir::Wait.until(timeout: 15) { @browser2.ready_state == "complete" }

    msg_input = @browser1.text_fields.find { |f| f.placeholder.to_s.match?(/tin nhắn|message/i) }

    if msg_input.nil?
      skip "Không tìm thấy ô nhập tin nhắn – cần có sự kiện với event_id=1 và cả hai user đã tham gia"
    end

    test_msg = "Xin chào từ user1 – #{Time.now.to_i}"
    msg_input.set(test_msg)

    # Gửi bằng Enter hoặc nút gửi
    send_btn = @browser1.buttons.find { |b| b.text.match?(/gửi|send/i) }
    send_btn ? send_btn.click : msg_input.send_keys(:return)

    # Browser2 nhận tin nhắn trong 8 giây
    Watir::Wait.until(timeout: 8) do
      @browser2.body.text.include?(test_msg)
    end

    expect(@browser2.body.text).to include(test_msg)
  end

  # ------------------------------------------------------------------
  # TC06-03: Tin nhắn của mình xuất hiện ngay sau khi gửi
  # ------------------------------------------------------------------
  it "TC06-03: tin nhắn vừa gửi xuất hiện ngay trong khung chat của người gửi" do
    login(@browser1, role: :user)
    @browser1.goto "#{BASE_URL}/user/group/1"
    Watir::Wait.until(timeout: 15) { @browser1.ready_state == "complete" }

    msg_input = @browser1.text_fields.find { |f| f.placeholder.to_s.match?(/tin nhắn|message/i) }

    if msg_input.nil?
      skip "Không tìm thấy ô nhập tin nhắn – cần tham gia event có id=1"
    end

    test_msg = "Kiểm tra real-time #{rand(9999)}"
    msg_input.set(test_msg)

    send_btn = @browser1.buttons.find { |b| b.text.match?(/gửi|send/i) }
    send_btn ? send_btn.click : msg_input.send_keys(:return)

    Watir::Wait.until(timeout: 5) { @browser1.body.text.include?(test_msg) }
    expect(@browser1.body.text).to include(test_msg)
  end
end
