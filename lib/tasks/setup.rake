# frozen_string_literal: true

namespace :billetto do
  desc "Setup the application and ingest events"

  task setup: :environment do
    Rake::Task["db:drop"].invoke
    Rake::Task["db:create"].invoke
    Rake::Task["db:migrate"].invoke

    IngestEventsService.new.call(limit: 20)
  end
end
