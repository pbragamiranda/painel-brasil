require "test_helper"
require "rake"
require "tmpdir"
require "fileutils"

class ContentSyncTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("content:sync")
    @tmp = Dir.mktmpdir("content_sync_task_test")
    FileUtils.cp_r("#{Rails.root.join('test/fixtures/files/content')}/.", @tmp)
  end

  teardown do
    Rake::Task["content:sync"].reenable
    FileUtils.remove_entry(@tmp) if @tmp && File.exist?(@tmp)
  end

  test "AC-9: task exits non-zero on an invalid content file" do
    data = YAML.safe_load_file(File.join(@tmp, "indicadores/selic.yml")).merge("slug" => "ruim", "fonte" => "xyz")
    File.write(File.join(@tmp, "indicadores/ruim.yml"), YAML.dump(data))

    exit_error = nil
    capture_io do
      exit_error = assert_raises(SystemExit) { Rake::Task["content:sync"].invoke(@tmp) }
    end

    assert_not_equal 0, exit_error.status
    assert_equal 0, Indicator.count
  end

  # covers: AC-9
  test "task succeeds on valid content" do
    capture_io { Rake::Task["content:sync"].invoke(@tmp) }

    assert_equal 1, Indicator.where(slug: "selic").count
  end
end
