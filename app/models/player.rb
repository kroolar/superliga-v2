class Player < ApplicationRecord
    # Returns chemistry score (0-100) with another player based on shared games
    def chemistry(other)
      shared_teams = Team.joins(:team_players)
        .where(team_players: { player_id: [self.id, other.id] })
        .group('teams.id')
        .having('COUNT(team_players.player_id) = 2')
      win = 0
      draw = 0
      loss = 0
      shared_teams.each do |team|
        player_team = team
        game = player_team.game
        opponent_team = game.teams.where.not(id: player_team.id).first
        next unless opponent_team && player_team.result && opponent_team.result

        if player_team.result == 0 && opponent_team.result == 0
          draw += 1
        elsif player_team.result == 0 && opponent_team.result > 0
          loss += 1
        elsif player_team.result > 0 && opponent_team.result == 0
          win += 1
        elsif player_team.result > opponent_team.result
          win += 1
        elsif player_team.result < opponent_team.result
          loss += 1
        else
          draw += 1
        end
      end
      total = win + draw + loss
      return nil if shared_teams.empty?
      # Chemistry formula: win=100, draw=50, loss=0 (average)
      score = ((win * 100) + (draw * 50)) / total
      score.round
    end
  has_many :team_players, dependent: :destroy
  has_many :teams, through: :team_players
  has_many :games, through: :teams
end
