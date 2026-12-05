# frozen_string_literal: true

require 'test_helper'

class ReportTest < ActiveSupport::TestCase
  test '日報の作成者は編集できる' do
    user = users(:alice)
    report = user.reports.build
    assert_equal true, report.editable?(user)
  end

  test '日報の作成者以外は編集できない' do
    user = users(:alice)
    other_user = User.new(name: 'Bob')
    report = user.reports.build

    assert_equal false, report.editable?(other_user)
  end

  test 'created_onは作成日を返す' do
    report = Report.new(
      created_at: '2026-11-15 00:30'.in_time_zone
    )

    assert_equal '2026-11-15'.to_date, report.created_on
  end

  test '本文の日報URLから言及先が保存され、URLを削除すると解除される' do
    report = reports(:ruby_study_report)
    mentioned_report = reports(:rails_study_report)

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
    report = reports(:ruby_study_report)
    mentioned_report = reports(:rails_study_report)

    report.update!(
      content: "http://localhost:3000/reports/#{mentioned_report.id} http://localhost:3000/reports/#{mentioned_report.id}"
    )

    assert_equal [mentioned_report.id], report.mentioning_reports.ids
  end

  test '自分自身の日報URLは言及先に登録されない' do
    report = reports(:ruby_study_report)

    report.update!(
      content: "http://localhost:3000/reports/#{report.id}"
    )

    assert_empty report.mentioning_reports
  end
end
