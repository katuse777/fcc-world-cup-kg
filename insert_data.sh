#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

TRUNCATE_RESULT=$($PSQL "TRUNCATE games, teams")

# We'll read the data from the games.csv file and insert the data into our worlcup database
# Teams will be stored in the teams table, and matches will be stored in the games table.
# Teams in the games table will be represented by their team_id which will be a foreign
# key from the teams table.
# Here is the structure of the games table
# game_id, year, round, winner_id, opponent_id, winner_goals, opponent_goals

# The teams table will simply have the team_id and team colummns.

# We'll read the .csv file line by line. During each iteration, we'll insert the
# teams into the teams table(IF THEY AREN'T ALREADY IN THE TABLE). Then, we will
# insert the match into the games table and use the teams' id's instead
# of the team names.\d

cat games.csv | while IFS=',' read YEAR ROUND WINNER OPP WIN_GOALS OPP_GOALS
do
  if [[ $YEAR == 'year' ]]
  then
    echo -e '\nSkipping header';
  else
    # Before adding a team to the database
    # Check If the team is not already in the database
    WINNER_ID=$($PSQL "select team_id from teams where name='$WINNER'")
    OPP_ID=$($PSQL "select team_id from teams where name='$OPP'")
    # Add the team to the teams table
    if [[ -z $WINNER_ID ]]
    then
      INSERT_WINNER_RESULT=$($PSQL "insert into teams (name) values('$WINNER')")
    fi

    if [[ -z $OPP_ID ]]
    then
      INSERT_OPP_RESULT=$($PSQL "insert into teams (name) values('$OPP')")
    fi
    # with the teams in the current match stored in the database, we can
    # add the match details now.
    # Add the match details to the games table
    # But first, let's make sure we have the team_ids for the participants
    # in the match
    if [[ -z $WINNER_ID ]]
    then
      WINNER_ID=$($PSQL "select team_id from teams where name='$WINNER'")
    fi
    if [[ -z $OPP_ID ]]
    then
      OPP_ID=$($PSQL "select team_id from teams where name='$OPP'")
    fi

    # Now, we insert the match details, finally
    INSERT_DETAILS_RESULT=$($PSQL "insert into games (year, round, winner_id, opponent_id, winner_goals, opponent_goals) values($YEAR, '$ROUND', $WINNER_ID, $OPP_ID, $WIN_GOALS, $OPP_GOALS)")
    # Done. The algorithm for inserting the games data into both tables is now set.  
  fi
done