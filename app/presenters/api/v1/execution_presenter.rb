module Api
  module V1
    class ExecutionPresenter
      def initialize(execution)
        @execution = execution
      end

      def as_json(*_args)
        {
          id: @execution.id,
          corridor_id: @execution.corridor_id,
          amount_cents: @execution.amount_cents,
          source_currency: @execution.source_currency,
          destination_currency: @execution.destination_currency,
          route: @execution.route,
          status: @execution.status,
          external_id: @execution.external_id,
          initiated_by: @execution.initiated_by,
          requires_manual_approval: @execution.requires_manual_approval,
          approved_by: @execution.approved_by,
          policy_flags: @execution.policy_flags,
          request_payload: @execution.request_payload,
          response_payload: @execution.response_payload,
          error_message: @execution.error_message,
          created_at: @execution.created_at.iso8601,
          updated_at: @execution.updated_at.iso8601
        }
      end
    end
  end
end
