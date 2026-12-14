# frozen_string_literal: true

require_relative "helper"

class TestDiscardStaleThreadLocalRepro < Minitest::Test
  def test_discard_called_outside_with_does_not_poison_next_checkout
    created = 0
    discarded = []
    pool = ConnectionPool.new(size: 1, timeout: 0.1) { created += 1; :"conn_#{created}" }

    # Calling discard_current_connection when no connection is checked out must not
    # silently discard a future healthy connection checked out on the same thread.
    pool.discard_current_connection { |conn| discarded << conn }

    c1 = pool.with { |c| c }
    c2 = pool.with { |c| c }

    assert_empty discarded
    assert_equal 1, pool.idle
    assert_equal c1, c2
  end
end
