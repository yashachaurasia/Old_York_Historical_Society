module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @stats = StatisticsService.get_dashboard_stats
      @case_by_year = StatisticsService.get_case_statistics_by_year
      @top_courts = StatisticsService.get_top_courts_by_case_count(10)
    end

    private

    def require_admin
      unless current_user&.admin?
        redirect_to root_path, alert: 'Access denied. Admin privileges required.'
      end
    end
  end
end

    #   @stats = {
    #     people: Person.count,
    #     courts: Court.count,
    #     cases: CourtCase.count,
    #     judgements: Judgement.count,
    #     accusations: Accusation.count,
    #     citations: Citation.count,
    #     punishments: Punishment.count,
    #     verdicts: Verdict.count,
    #     participations: Participation.count,
    #     relationships: Relationship.count,
    #     users: User.count
    #   }
    # end