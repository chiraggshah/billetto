# frozen_string_literal: true

class IngestEventsService
  def initialize
    @service = FetchEventsService.new
    @errors = []
  end

  def call(limit: FetchEventsService::DEFAULT_LIMIT)
    ingest_events(limit)

    if @errors.any?
      Rails.logger.error "Error importing #{@errors.count} events: #{@errors.inspect}"
    else
      Rails.logger.info "All events ingested successfully"
    end
  end

  private

    def ingest_events(limit)
      events(limit).each do |event|
        ingest_event(event)
      rescue => e
        @errors << { event_id: event["id"], error: e.message }
      end
    end

    def events(limit)
      @service.call(limit:)["data"]
    end

    def ingest_event(event)
      Event.create!(
        billetto_id: event["id"],
        title: event["title"],
        description: event["description"],
        image_link: event["image_link"],
        starts_at: event["startdate"],
        ends_at: event["enddate"],
        state: Event.states[event["state"].to_sym]
      )
    end
end
