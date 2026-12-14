# frozen_string_literal: true

require_relative "helper"

class TestWithExceptionFalseRepro < Minitest::Test
  def test_with_exception_false_returns_nil_without_checkin_error
    pool = ConnectionPool.new(size: 1, timeout: 0.05) { Object.new }
    held = Queue.new
    release = Queue.new

    holder = Thread.new do
      pool.with do |_conn|
        held << true
        release.pop
      end
    end
    held.pop

    yielded = :not_called
    result = pool.with(timeout: 0.01, exception: false) do |conn|
      yielded = conn
      conn
    end

    assert_nil yielded
    assert_nil result
  ensure
    release << true
    holder&.join
  end
end
