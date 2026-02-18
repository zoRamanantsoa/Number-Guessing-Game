#!/bin/bash

#Database PSQL variable
PSQL="psql  --username=freecodecamp --dbname=number_guess -t --no-align -c"

#Initialization
TARGET=$(( RANDOM % 1000 + 1 ))
START=0
GUESS=0
FOUND=0

#Query the username
while [[ $START -eq 0 ]]; do
	echo "Enter your username:"
	read USERNAME
	if [[ $USERNAME =~ ^.{1,22}$ ]]; then
		USER="$($PSQL "SELECT username, games_played, best_game FROM users WHERE username='$USERNAME';")"
		START=1
	fi
done

#Test if the user has already played before
if [[ -z $USER ]]; then
	echo "Welcome, $USERNAME! It looks like this is your first time here."
else
	IFS="|" read -r NAME GAMES_PLAYED BEST_GAME <<< "$USER"
	echo "Welcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."

fi

#The game begin
echo "Guess the secret number between 1 and 1000:"
while [[ $FOUND -eq 0 ]]; do
	((GUESS++))
	read ANSWER
	if [[ ! $ANSWER =~ ^[0-9]+$ ]]; then
		echo "That is not an integer, guess again:"
	elif [[ $ANSWER -eq $TARGET ]]; then
		((FOUND++))
		echo "You guessed it in $GUESS tries. The secret number was $TARGET. Nice job!"
		if [[ -z $USER ]]; then
			INSERT="$($PSQL "INSERT INTO users (username, games_played, best_game) values ('$USERNAME', 1, $GUESS);")"
		else
			if [[ $GUESS -lt $BEST_GAME ]]; then
				BEST_GAME=$GUESS
			fi
			((GAMES_PLAYED++))
			UPDATE="$($PSQL "UPDATE users set games_played = $GAMES_PLAYED, best_game = $BEST_GAME;")"
		fi
	elif [[ $ANSWER -gt $TARGET ]]; then
		echo "It's lower than that, guess again:"
	else
		echo "It's higher than that, guess again:"
	fi
done
