# frozen_string_literal: true

require 'test_helper'

class ReportTest < ActiveSupport::TestCase
  test '日報の作成者は編集できる' do
    user = users(:alice)
    report = reports(:ruby_study)
    assert report.editable?(user)
  end

  test '日報の作成者以外は編集できない' do
    report = reports(:ruby_study)
    other_user = User.new(name: 'Bob')

    assert_equal false, report.editable?(other_user)
  end

  test 'created_onは作成日を返す' do
    report = Report.new(
      created_at: '2026-11-15 00:30'.in_time_zone
    )

    assert_equal '2026-11-15'.to_date, report.created_on
  end

  test '本文の日報URLから言及先が保存され、URLを削除すると解除される' do
    report = reports(:ruby_study)
    mentioned_report = reports(:rails_study)

    report.update!(
      content: "http://localhost:3000/reports/#{mentioned_report.id}"
    )

    assert_equal [mentioned_report.id], report.reload.mentioning_report_ids

    report.update!(
      content: 'URLを削除しました'
    )

    assert_empty report.reload.mentioning_report_ids
  end

  test '同じ日報URLが複数あっても言及先は重複しない' do
    report = reports(:ruby_study)
    mentioned_report = reports(:rails_study)

    url = "http://localhost:3000/reports/#{mentioned_report.id}"
    report.update!(content: "#{url} #{url}")

    assert_equal [mentioned_report.id], report.mentioning_reports.ids
  end

  test '自分自身の日報URLは言及先に登録されない' do
    report = reports(:ruby_study)

    report.update!(
      content: "http://localhost:3000/reports/#{report.id}"
    )

    assert_empty report.mentioning_reports
  end

  test '存在しない日報URLは言及先に登録されない' do
    report = reports(:ruby_study)
    mentioned_report = reports(:rails_study)
    missing_id = Report.maximum(:id) + 1

    existing_url = "http://localhost:3000/reports/#{mentioned_report.id}"
    missing_url = "http://localhost:3000/reports/#{missing_id}"
    report.update!(content: "#{existing_url} #{missing_url}")

    assert_equal [mentioned_report.id], report.reload.mentioning_report_ids
  end

  test '異なる日報URLが複数あると、それぞれが言及先に登録される' do
    report = reports(:ruby_study)
    rails_report = reports(:rails_study)
    testing_report = report.user.reports.create!(
      title: 'テストの学習',
      content: 'Minitestの勉強をしました'
    )

    rails_url = "http://localhost:3000/reports/#{rails_report.id}"
    testing_url = "http://localhost:3000/reports/#{testing_report.id}"
    report.update!(content: "#{rails_url} #{testing_url}")

    expected_ids = [rails_report.id, testing_report.id].sort
    assert_equal expected_ids, report.reload.mentioning_report_ids.sort
  end
end
