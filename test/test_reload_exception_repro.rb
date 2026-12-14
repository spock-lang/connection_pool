# frozen_string_literal: true

require_relative "helper"

class TestReloadExceptionRepro < Minitest::Test
  def test_reload_does_not_brick_pool_when_close_block_raises
    created = 0
    pool = ConnectionPool.new(size: 2, timeout: 0.1) { created += 1; Object.new }
    pool.with { |c| c }

    assert_raises(IOError) do
      pool.reload { |_conn| raise IOError, "socket already closed" }
    end

    # Pool was reloaded, not shut down: subsequent checkouts MUST succeed
    conn = pool.with { |c| c }
    refute_nil conn
    assert_equal 2, created
  end
end
