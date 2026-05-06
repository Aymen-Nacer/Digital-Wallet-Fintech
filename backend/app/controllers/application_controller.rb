class ApplicationController < ActionController::API
  # StandardError must be registered FIRST — Rails rescue_from is last-registered-wins,
  # so more-specific handlers below will take priority over this catch-all.
  rescue_from StandardError do |e|
    Rails.logger.error("Unexpected error: #{e.message}\n#{e.backtrace&.first(10)&.join("\n")}")
    render json: error_response(500, "Internal Server Error", "An unexpected error occurred"),
           status: :internal_server_error
  end

  rescue_from ArgumentError do |e|
    Rails.logger.warn("Invalid argument: #{e.message}")
    render json: error_response(400, "Bad Request", e.message), status: :bad_request
  end

  rescue_from ActiveRecord::StaleObjectError do |e|
    Rails.logger.warn("Optimistic locking failure: #{e.message}")
    render json: error_response(
      409,
      "Concurrent Modification",
      "Transaction could not be completed due to concurrent modification, please retry"
    ), status: :conflict
  end

  rescue_from ActiveRecord::RecordInvalid do |e|
    Rails.logger.warn("Validation failed: #{e.message}")
    render json: error_response(422, "Validation Error", e.record.errors.full_messages.join(", ")),
           status: :unprocessable_entity
  end

  rescue_from ResourceNotFoundException do |e|
    Rails.logger.warn("Resource not found: #{e.message}")
    render json: error_response(404, "Not Found", e.message), status: :not_found
  end

  rescue_from DuplicateResourceException do |e|
    Rails.logger.warn("Duplicate resource: #{e.message}")
    render json: error_response(409, "Conflict", e.message), status: :conflict
  end

  rescue_from InsufficientBalanceException do |e|
    Rails.logger.warn("Insufficient balance: #{e.message}")
    render json: error_response(422, "Insufficient Balance", e.message), status: :unprocessable_entity
  end

  rescue_from InvalidTransferException do |e|
    Rails.logger.warn("Invalid transfer: #{e.message}")
    render json: error_response(400, "Invalid Transfer", e.message), status: :bad_request
  end

  rescue_from IdempotencyConflictException do |e|
    Rails.logger.warn("Idempotency key conflict: #{e.message}")
    render json: error_response(409, "Idempotency Conflict", e.message), status: :conflict
  end

  private

  def error_response(status, error, message, details = nil)
    response = {
      status: status,
      error: error,
      message: message,
      timestamp: Time.current.iso8601(3)
    }
    response[:details] = details if details
    response
  end
end
