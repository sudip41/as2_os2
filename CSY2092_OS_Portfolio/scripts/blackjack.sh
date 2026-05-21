#!/bin/bash

# CSY2092 Operating Systems
# Task 4: Blackjack Game
# This script simulates a simple Blackjack game.
# It uses arrays and functions to manage the deck, player hand and dealer hand.

# Arrays for the deck and hands
deck=()
player_hand=()
dealer_hand=()

# Function to create a full deck of 52 cards
create_deck() {
    deck=()

    suits=("Hearts" "Diamonds" "Clubs" "Spades")
    ranks=("A" "2" "3" "4" "5" "6" "7" "8" "9" "10" "J" "Q" "K")

    for suit in "${suits[@]}"
    do
        for rank in "${ranks[@]}"
        do
            deck+=("$rank of $suit")
        done
    done
}

# Function to shuffle the deck
shuffle_deck() {
    local total_cards=${#deck[@]}
    local i
    local random_index
    local temp

    for (( i=0; i<total_cards; i++ ))
    do
        random_index=$(( RANDOM % total_cards ))

        temp="${deck[$i]}"
        deck[$i]="${deck[$random_index]}"
        deck[$random_index]="$temp"
    done
}

# Function to deal one card from the deck
deal_card() {
    local card="${deck[0]}"

    # Remove the first card from the deck after dealing it
    deck=("${deck[@]:1}")

    echo "$card"
}

# Function to get the value of one card
get_card_value() {
    local card=$1
    local rank

    rank=$(echo "$card" | cut -d' ' -f1)

    if [[ "$rank" == "A" ]]; then
        echo 11
    elif [[ "$rank" == "J" || "$rank" == "Q" || "$rank" == "K" ]]; then
        echo 10
    else
        echo "$rank"
    fi
}

# Function to calculate the total score of a hand
calculate_score() {
    local hand=("$@")
    local score=0
    local ace_count=0
    local card
    local rank
    local value

    for card in "${hand[@]}"
    do
        rank=$(echo "$card" | cut -d' ' -f1)
        value=$(get_card_value "$card")

        score=$(( score + value ))

        if [[ "$rank" == "A" ]]; then
            ace_count=$(( ace_count + 1 ))
        fi
    done

    # If score is over 21, convert Ace from 11 to 1 by subtracting 10
    while (( score > 21 && ace_count > 0 ))
    do
        score=$(( score - 10 ))
        ace_count=$(( ace_count - 1 ))
    done

    echo "$score"
}

# Function to show a hand
show_hand() {
    local owner=$1
    shift
    local hand=("$@")
    local card

    echo "$owner cards:"

    for card in "${hand[@]}"
    do
        echo "  - $card"
    done
}

# Function to check for blackjack
is_blackjack() {
    local hand=("$@")
    local score

    score=$(calculate_score "${hand[@]}")

    if (( ${#hand[@]} == 2 && score == 21 )); then
        return 0
    else
        return 1
    fi
}

# Function for the player's turn
player_turn() {
    local choice
    local player_score

    while true
    do
        clear
        echo "======================================"
        echo "              Blackjack"
        echo "======================================"
        echo

        show_hand "Player" "${player_hand[@]}"
        player_score=$(calculate_score "${player_hand[@]}")
        echo "Player score: $player_score"
        echo

        echo "Dealer visible card:"
        echo "  - ${dealer_hand[0]}"
        echo

        if (( player_score > 21 )); then
            echo "Player busts. Score is over 21."
            return
        fi

        read -p "Do you want to hit or stand? [h/s]: " choice

        if [[ "$choice" == "h" || "$choice" == "H" ]]; then
            player_hand+=("$(deal_card)")
        elif [[ "$choice" == "s" || "$choice" == "S" ]]; then
            return
        else
            echo "Invalid choice. Please enter h for hit or s for stand."
            read -p "Press Enter to continue..."
        fi
    done
}

# Function for the dealer's turn
dealer_turn() {
    local dealer_score

    while true
    do
        dealer_score=$(calculate_score "${dealer_hand[@]}")

        if (( dealer_score < 17 )); then
            dealer_hand+=("$(deal_card)")
        else
            return
        fi
    done
}

# Function to show final result
show_final_result() {
    local player_score
    local dealer_score

    player_score=$(calculate_score "${player_hand[@]}")
    dealer_score=$(calculate_score "${dealer_hand[@]}")

    clear
    echo "======================================"
    echo "            Final Result"
    echo "======================================"
    echo

    show_hand "Player" "${player_hand[@]}"
    echo "Player score: $player_score"
    echo

    show_hand "Dealer" "${dealer_hand[@]}"
    echo "Dealer score: $dealer_score"
    echo

    if is_blackjack "${player_hand[@]}" && is_blackjack "${dealer_hand[@]}"; then
        echo "Result: Push. Both player and dealer have Blackjack."
    elif is_blackjack "${player_hand[@]}"; then
        echo "Result: Player wins with Blackjack."
    elif is_blackjack "${dealer_hand[@]}"; then
        echo "Result: Dealer wins with Blackjack."
    elif (( player_score > 21 )); then
        echo "Result: Player busts. Dealer wins."
    elif (( dealer_score > 21 )); then
        echo "Result: Dealer busts. Player wins."
    elif (( player_score > dealer_score )); then
        echo "Result: Player wins."
    elif (( player_score < dealer_score )); then
        echo "Result: Dealer wins."
    else
        echo "Result: Push. Scores are equal."
    fi
}

# Function to start one round of Blackjack
play_game() {
    player_hand=()
    dealer_hand=()

    create_deck
    shuffle_deck

    player_hand+=("$(deal_card)")
    dealer_hand+=("$(deal_card)")
    player_hand+=("$(deal_card)")
    dealer_hand+=("$(deal_card)")

    if is_blackjack "${player_hand[@]}" || is_blackjack "${dealer_hand[@]}"; then
        show_final_result
        return
    fi

    player_turn

    player_score=$(calculate_score "${player_hand[@]}")

    if (( player_score <= 21 )); then
        dealer_turn
    fi

    show_final_result
}

# Main program loop
while true
do
    play_game

    echo
    read -p "Would you like to play again? [y/n]: " again

    if [[ "$again" != "y" && "$again" != "Y" ]]; then
        echo "Program closed. Goodbye."
        break
    fi
done
