class PlayersController < ApplicationController
  def index    # Get total played games (where played = true)
    @total_played_games = Game.where(played: true).count
    players = Player.includes(teams: { game: :teams }).all

    @players_stats = players.map do |player|
      teams = player.teams.includes(game: :teams)
      played_teams = teams.joins(:game).where(games: { played: true })
      games_played = played_teams.count

      wins = 0
      draws = 0
      losses = 0
      total_result = 0
      points = 0

      played_teams.each do |team|
        game = team.game
        opponent_team = game.teams.where.not(id: team.id).first
        if team.result.nil? || opponent_team.nil? || opponent_team.result.nil?
          next
        end
        team_score = team.result
        opponent_score = opponent_team.result
        if team_score == 0 && opponent_score == 0
          draws += 1
          points += 1
          total_result += 0
        elsif team_score == 0 && opponent_score > 0
          losses += 1
          points += 0
          total_result -= opponent_score
        elsif team_score > 0 && opponent_score == 0
          wins += 1
          points += 3
          total_result += team_score
        elsif team_score > opponent_score
          wins += 1
          points += 3
          total_result += (team_score - opponent_score)
        elsif team_score < opponent_score
          losses += 1
          points += 0
          total_result -= (opponent_score - team_score)
        else
          draws += 1
          points += 1
          total_result += 0
        end
      end

      frequency = @total_played_games > 0 ? ((games_played.to_f / @total_played_games) * 100).round(1) : 0
      last_5_teams = teams.joins(:game).where(games: { played: true }).order("games.date DESC").limit(5)
      points_per_game = games_played > 0 ? (points.to_f / games_played).round(2) : 0

      {
        player: player,
        games_played: games_played,
        wins: wins,
        draws: draws,
        losses: losses,
        total_result: total_result,
        frequency: frequency,
        last_5_teams: last_5_teams,
        points: points,
        points_per_game: points_per_game
      }
    end

    # Sort by points (desc), then by total_result (desc)
    @players_stats.sort_by! { |stat| [ -stat[:points], -stat[:total_result] ] }
  end

  def show
    @player = Player.find(params[:id])
    @games = @player.games

    # Chemistry calculation
    all_players = Player.where.not(id: @player.id)
    chemistry_stats = []

    all_players.each do |other|
      shared_teams = Team.joins(:team_players)
        .where(team_players: { player_id: [@player.id, other.id] })
        .group('teams.id')
        .having('COUNT(team_players.player_id) = 2')
      win = 0
      draw = 0
      loss = 0
      result_points = 0
      total_points = 0
      shared_teams.each do |team|
        player_team = team
        game = player_team.game
        opponent_team = game.teams.where.not(id: player_team.id).first
        next unless opponent_team && player_team.result && opponent_team.result

        if player_team.result == 0 && opponent_team.result == 0
          draw += 1
          total_points += 1
        elsif player_team.result == 0 && opponent_team.result > 0
          loss += 1
          total_points += 0
        elsif player_team.result > 0 && opponent_team.result == 0
          win += 1
          total_points += 3
        elsif player_team.result > opponent_team.result
          win += 1
          total_points += 3
        elsif player_team.result < opponent_team.result
          loss += 1
          total_points += 0
        else
          draw += 1
          total_points += 1
        end
        result_points += player_team.result
      end
      chemistry_stats << {
        player: other,
        win: win,
        draw: draw,
        loss: loss,
        points: total_points,
        result_points: result_points,
        games: shared_teams.size
      }
    end
    @chemistry_stats = chemistry_stats.sort_by { |stat| [-stat[:points], -stat[:result_points]] }
  end
end
