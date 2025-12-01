# frozen_string_literal: true

class IngestEventsService
  def initialize
    @service = FetchEventsService.new
    @errors = []
  end

  def call(limit: FetchEventsService::DEFAULT_LIMIT)
    ingest_events(limit)

    if @errors.any?
      puts "Error importing #{@errors.count} events: #{@errors.inspect}"
    else
      puts "All events ingested successfully"
    end
  end

  private

    def ingest_events(limit)
      events(limit).each do |attributes|
        ingest_event(attributes)
      rescue => e
        @errors << { event_id: attributes["id"], error: e.message }
      end
    end

    def events(limit)
      @service.call(limit:)["data"]
    end

    def ingest_event(attributes)
      event = Event.find_or_initialize_by(billetto_id: attributes["id"])
      event.assign_attributes(
        title: attributes["title"],
        description: attributes["description"],
        image_link: attributes["image_link"],
        starts_at: attributes["startdate"],
        ends_at: attributes["enddate"],
        state: Event.states[attributes["state"].to_sym]
      )
      event.save!
    end
end
