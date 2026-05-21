#!/bin/bash


# Task 1: Area Calculation Script
# Calculates the area of a rectangle.

# Check if the input is a valid positive number
is_valid_number() {
    local value=$1

    if [[ $value =~ ^[0-9]+([.][0-9]+)?$ ]]; then
        return 0
    else
        return 1
    fi
}

# Whiptail error message box
show_error() {
    local message=$1
    whiptail --title "Input Error" --msgbox "$message" 10 60
}

# Read and validate a number.
read_number() {
    local title=$1
    local prompt_message=$2
    local input_value=""

    while true
    do
        input_value=$(whiptail --title "$title" --inputbox "$prompt_message" 10 60 3>&1 1>&2 2>&3)

        # If the user presses Cancel or Esc, return to the main menu.
        if [[ $? -ne 0 ]]; then
            echo "CANCELLED"
            return
        fi

        if is_valid_number "$input_value"; then
            echo "$input_value"
            return
        else
            show_error "Please enter a valid positive number. Examples: 12 or 12.5"
        fi
    done
}

# Calculate all area values.
calculate_area() {
    local unit_choice=$1
    local width=$2
    local height=$3

    if [[ $unit_choice == "CM" ]]; then
        area_cm=$(echo "scale=4; $width * $height" | bc)
        area_in=$(echo "scale=4; $area_cm / 6.4516" | bc)
        input_unit="centimetres"
    else
        area_in=$(echo "scale=4; $width * $height" | bc)
        area_cm=$(echo "scale=4; $area_in * 6.4516" | bc)
        input_unit="inches"
    fi
}

# Display the final result.
display_result() {
    local display_choice=$1
    local result_message=""

    result_message="Input unit: $input_unit\n"
    result_message="${result_message}Width: $width\n"
    result_message="${result_message}Height: $height\n\n"

    if [[ $display_choice == "CENTIMETRES" ]]; then
        result_message="${result_message}Area in square centimetres: $area_cm cm^2"
    elif [[ $display_choice == "INCHES" ]]; then
        result_message="${result_message}Area in square inches: $area_in in^2"
    else
        result_message="${result_message}Area in square inches: $area_in in^2\n"
        result_message="${result_message}Area in square centimetres: $area_cm cm^2"
    fi

    whiptail --title "Rectangle Area Result" --msgbox "$result_message" 16 70
}

# Main program loop.
while true
do
    unit_choice=$(whiptail --title "Rectangle Area Calculator" \
        --menu "Choose the unit for width and height:" 15 70 4 \
        "CM" "Enter dimensions in centimetres" \
        "INCH" "Enter dimensions in inches" \
        "QUIT" "Quit the program" \
        3>&1 1>&2 2>&3)

    # If Cancel or Esc is pressed, close the program.
    if [[ $? -ne 0 ]]; then
        whiptail --title "Exit" --msgbox "Program closed. Goodbye." 8 45
        break
    fi

    if [[ $unit_choice == "QUIT" ]]; then
        whiptail --title "Exit" --msgbox "Program closed. Goodbye." 8 45
        break
    fi

    width=$(read_number "Rectangle Width" "Enter the width:")

    if [[ $width == "CANCELLED" ]]; then
        continue
    fi

    height=$(read_number "Rectangle Height" "Enter the height:")

    if [[ $height == "CANCELLED" ]]; then
        continue
    fi

    display_choice=$(whiptail --title "Display Area" \
        --menu "Choose how you want to display the area:" 15 70 4 \
        "CENTIMETRES" "Display area in square centimetres" \
        "INCHES" "Display area in square inches" \
        "BOTH" "Display square inches and square centimetres" \
        3>&1 1>&2 2>&3)

    if [[ $? -ne 0 ]]; then
        continue
    fi

    calculate_area "$unit_choice" "$width" "$height"
    display_result "$display_choice"

    whiptail --title "Continue" --yesno "Would you like to calculate another rectangle area?" 10 60

    if [[ $? -ne 0 ]]; then
        whiptail --title "Exit" --msgbox "Program closed. Goodbye." 8 45
        break
    fi
done
