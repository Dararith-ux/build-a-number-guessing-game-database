
#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t -A -q -c"

SECRET_NUMBER=$((RANDOM % 1000 + 1))
NUMBER_OF_GUESSES=0

# Ask for username
echo "Enter your username:"
IFS= read -r USERNAME

SAFE_USERNAME=${USERNAME//\'/\'\'}

# Check whether username exists
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$SAFE_USERNAME'")

if [[ -z $USER_ID ]]
then
  # New user
  USER_ID=$($PSQL "INSERT INTO users(username) VALUES('$SAFE_USERNAME') RETURNING user_id")

  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Returning user
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")

  BEST_GAME=$($PSQL "SELECT COALESCE(MIN(number_of_guesses), 0) FROM games WHERE user_id=$USER_ID")

  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Start the game
echo "Guess the secret number between 1 and 1000:"

while read -r GUESS
do
  NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

  if [[ ! $GUESS =~ ^[+-]?[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"

  elif [ "$GUESS" -gt "$SECRET_NUMBER" ]
  then
    echo "It's lower than that, guess again:"

  elif [ "$GUESS" -lt "$SECRET_NUMBER" ]
  then
    echo "It's higher than that, guess again:"

  else
    # Save completed game
    $PSQL "INSERT INTO games(user_id, number_of_guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)" > /dev/null

    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    break
  fi
done
