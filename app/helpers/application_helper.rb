
module ApplicationHelper
	# Returns the chemistry color for two players based on their shared games
	def chemistry_color(player1, player2)
		return '#a3a3a3' if player1.nil? || player2.nil?
		shared_teams = player1.teams & player2.teams
		return '#a3a3a3' if shared_teams.empty?
		wins = 0
		draws = 0
		losses = 0
		shared_teams.each do |shared_team|
			game = shared_team.game
			next unless game&.played && game.teams.count == 2
			t1 = game.teams.find { |t| t.players.include?(player1) }
			# Both players must be on the same team for chemistry
			next unless t1 && t1.players.include?(player2)
			opp = game.teams.where.not(id: t1.id).first
			next unless opp && !t1.result.nil? && !opp.result.nil?
			if t1.result == 0 && opp.result == 0
				draws += 1
			elsif t1.result > opp.result
				wins += 1
			elsif t1.result < opp.result
				losses += 1
			end
		end
		if wins == 0 && losses == 0 && draws > 0
			'#fbbf24' # yellow
		elsif wins == losses && (wins > 0 || losses > 0)
			'#fbbf24' # yellow
		elsif wins > losses
			'#22c55e' # green
		elsif losses > wins
			'#ef4444' # red
		else
			'#a3a3a3' # gray
		end
	end
end
