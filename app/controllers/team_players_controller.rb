class TeamPlayersController < ApplicationController
  before_action :set_game

  def swap
    return head :forbidden if @game.played

    player_id = params[:player_id].to_i
    from_team_id = params[:from_team_id].to_i
    to_team_id = params[:to_team_id].to_i

    team_player = TeamPlayer.find_by(player_id: player_id, team_id: from_team_id)
    if team_player && Team.exists?(to_team_id)
      team_player.update!(team_id: to_team_id)
      flash[:notice] = 'Zawodnik został przeniesiony.'
    else
      flash[:alert] = 'Nie można przenieść zawodnika.'
    end
    redirect_to game_path(@game)
  end

  private
  def set_game
    @game = Game.find(params[:id])
  end
end
