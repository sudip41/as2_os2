#!/bin/bash

# Task 3: Bonus Calculation for Car Salespersons

# Car average prices
PRICE_A=31095
PRICE_B=33162
PRICE_C=42537
PRICE_E=54437
PRICE_AMG=79660

# Basic monthly salary
BASIC_SALARY=2000

# Arrays to store salesperson records
names=()
sales_totals=()
bonus_values=()
gross_salaries=()
tax_values=()
net_salaries=()

# Regex check for whole number input
is_number() {
    if [[ $1 =~ ^[0-9]+$ ]]; then
        return 0
    else
        return 1
    fi
}

# Regx check for input is letters and spaces only
is_name() {
    if [[ $1 =~ ^[A-Za-z]+([[:space:]][A-Za-z]+)*$ ]]; then
        return 0
    else
        return 1
    fi
}

# Read a valid whole number
get_number() {
    local question=$1
    local value

    while true
    do
        read -p "$question" value

        if is_number "$value"; then
            echo "$value"
            return
        else
            echo "Invalid input. Please enter a whole number." >&2
        fi
    done
}

# Read a valid name
get_name() {
    local question=$1
    local value

    while true
    do
        read -p "$question" value

        if is_name "$value"; then
            echo "$value"
            return
        else
            echo "Invalid input. Please use letters and spaces only." >&2
        fi
    done
}

# Calculate bonus
get_bonus() {
    local sales=$1

    if (( sales > 650000 )); then
        echo 30000
    elif (( sales > 500000 )); then
        echo 25000
    elif (( sales > 400000 )); then
        echo 20000
    elif (( sales > 300000 )); then
        echo 15000
    elif (( sales >= 200000 )); then
        echo 10000
    else
        echo 0
    fi
}

# Calculate monthly tax from monthly gross salary
get_tax() {
    local monthly_gross=$1
    local annual_gross
    local annual_tax
    local monthly_tax

    annual_gross=$(( monthly_gross * 12 ))

    if (( annual_gross <= 12500 )); then
        annual_tax=0
    elif (( annual_gross <= 50000 )); then
        annual_tax=$(echo "scale=2; ($annual_gross - 12500) * 0.20" | bc)
    else
        annual_tax=$(echo "scale=2; (50000 - 12500) * 0.20 + ($annual_gross - 50000) * 0.40" | bc)
    fi

    monthly_tax=$(echo "scale=2; $annual_tax / 12" | bc)
    echo "$monthly_tax"
}

# Swap two salesperson records
swap_records() {
    local first=$1
    local second=$2
    local temp

    temp="${names[$first]}"
    names[$first]="${names[$second]}"
    names[$second]="$temp"

    temp="${sales_totals[$first]}"
    sales_totals[$first]="${sales_totals[$second]}"
    sales_totals[$second]="$temp"

    temp="${bonus_values[$first]}"
    bonus_values[$first]="${bonus_values[$second]}"
    bonus_values[$second]="$temp"

    temp="${gross_salaries[$first]}"
    gross_salaries[$first]="${gross_salaries[$second]}"
    gross_salaries[$second]="$temp"

    temp="${tax_values[$first]}"
    tax_values[$first]="${tax_values[$second]}"
    tax_values[$second]="$temp"

    temp="${net_salaries[$first]}"
    net_salaries[$first]="${net_salaries[$second]}"
    net_salaries[$second]="$temp"
}

# Bubble sort by salesperson name
bubble_sort() {
    local total=${#names[@]}
    local i
    local j

    for (( i=0; i<total-1; i++ ))
    do
        for (( j=0; j<total-i-1; j++ ))
        do
            if [[ "${names[$j]}" > "${names[$((j+1))]}" ]]; then
                swap_records "$j" "$((j+1))"
            fi
        done
    done
}

# Display the results table
show_results() {
    local total=${#names[@]}
    local i

    echo
    echo "======================================================================"
    echo "               Mercedes Benz Salesperson Salary Report"
    echo "======================================================================"
    echo "Month: $month"
    echo "----------------------------------------------------------------------"
    printf "%-20s %-12s %-10s %-12s %-10s %-12s\n" "Name" "Sales" "Bonus" "Gross" "Tax" "Net"
    echo "----------------------------------------------------------------------"

    for (( i=0; i<total; i++ ))
    do
        printf "%-20s £%-11s £%-9s £%-11s £%-9s £%-11s\n" \
        "${names[$i]}" \
        "${sales_totals[$i]}" \
        "${bonus_values[$i]}" \
        "${gross_salaries[$i]}" \
        "${tax_values[$i]}" \
        "${net_salaries[$i]}"
    done

    echo "======================================================================"
}

# Save results to a file
save_results() {
    local full_file_path="$file_path/$file_name"
    local total=${#names[@]}
    local i

    {
        echo "Mercedes Benz Salesperson Salary Report"
        echo "Month: $month"
        echo "======================================================================"
        printf "%-20s %-12s %-10s %-12s %-10s %-12s\n" "Name" "Sales" "Bonus" "Gross" "Tax" "Net"
        echo "----------------------------------------------------------------------"

        for (( i=0; i<total; i++ ))
        do
            printf "%-20s £%-11s £%-9s £%-11s £%-9s £%-11s\n" \
            "${names[$i]}" \
            "${sales_totals[$i]}" \
            "${bonus_values[$i]}" \
            "${gross_salaries[$i]}" \
            "${tax_values[$i]}" \
            "${net_salaries[$i]}"
        done

        echo "======================================================================"
    } > "$full_file_path"

    echo
    echo "Results saved to: $full_file_path"
}

# Main program
clear
echo "======================================================================"
echo "              Mercedes Benz Bonus Calculation Program"
echo "======================================================================"
echo

month=$(get_name "Enter month: ")

while true
do
    salesperson_count=$(get_number "Enter number of salespersons [3-20]: ")

    if (( salesperson_count >= 3 && salesperson_count <= 20 )); then
        break
    else
        echo "You must enter between 3 and 20 salespersons."
    fi
done

for (( i=0; i<salesperson_count; i++ ))
do
    echo
    echo "Salesperson $((i+1)) of $salesperson_count"
    echo "----------------------------------------------------------------------"

    name=$(get_name "Enter salesperson name: ")

    a_sold=$(get_number "Enter number of A Class cars sold: ")
    b_sold=$(get_number "Enter number of B Class cars sold: ")
    c_sold=$(get_number "Enter number of C Class cars sold: ")
    e_sold=$(get_number "Enter number of E Class cars sold: ")
    amg_sold=$(get_number "Enter number of AMG C65 cars sold: ")

    total_sales=$(( a_sold * PRICE_A + b_sold * PRICE_B + c_sold * PRICE_C + e_sold * PRICE_E + amg_sold * PRICE_AMG ))

    bonus=$(get_bonus "$total_sales")
    gross_salary=$(( BASIC_SALARY + bonus ))
    tax=$(get_tax "$gross_salary")
    net_salary=$(echo "scale=2; $gross_salary - $tax" | bc)

    names+=("$name")
    sales_totals+=("$total_sales")
    bonus_values+=("$bonus")
    gross_salaries+=("$gross_salary")
    tax_values+=("$tax")
    net_salaries+=("$net_salary")
done

bubble_sort
show_results

echo
while true
do
    read -p "Enter file path to save results: " file_path

    if [[ -d "$file_path" ]]; then
        break
    else
        echo "Invalid path. Please enter an existing folder path."
    fi
done

while true
do
    read -p "Enter file name, for example bonus_results.txt: " file_name

    if [[ $file_name =~ ^[A-Za-z0-9._-]+$ ]]; then
        break
    else
        echo "Invalid file name. Use letters, numbers, dots, underscores or hyphens only."
    fi
done

save_results

echo
echo "Program finished."
