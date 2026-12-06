namespace :content do
  desc "Load content/ (secoes, fontes, indicadores) into the database. Optional argument: content root"
  task :sync, [ :root ] => :environment do |_task, args|
    root = args[:root].presence || Rails.root.join("content")
    result = ContentSync.call(root: root)
    puts I18n.t("content_sync.summary", **result.to_h)
  rescue ContentSync::InvalidContent => e
    abort I18n.t("content_sync.failed", message: e.message)
  end
end
