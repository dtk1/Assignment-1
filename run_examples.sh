#!/usr/bin/env bash
set -e

# Script to build, compile, and run all Assignment 1 example programs.

echo "=========================================================="
echo "  Assignment 1: 'for' and 'do/while' Loop Demonstration   "
echo "=========================================================="
echo

# 1. Build the compiler and runtime
echo "==> Building compiler (rwetac) and runtime..."
cargo build --quiet --workspace

echo
echo "==> Running example programs..."
echo "----------------------------------------------------------"

PASSED=0
TOTAL=0
FAILED=0

for eta_file in examples/*.eta; do
    [ -f "$eta_file" ] || continue
    TOTAL=$((TOTAL + 1))
    base_name=$(basename "$eta_file")
    wat_file="${eta_file%.eta}.wat"

    # Extract expected value from source comments
    expected=$(grep -E "^// EXPECT:" "$eta_file" | head -n 1 | awk '{print $3}')

    # 1. Compile .eta -> .wat
    ./target/debug/rwetac "$eta_file"

    if [ ! -f "$wat_file" ]; then
        echo "[-] FAIL: $base_name did not produce $wat_file"
        FAILED=$((FAILED + 1))
        continue
    fi

    # 2. Run .wat using runtime and capture output
    output=$(./target/debug/runtime "$wat_file" 2>&1)
    rm -f "$wat_file"

    # Extract return value: Result : [I64(X)]
    result=$(echo "$output" | grep "Result :" | sed -E 's/.*Result : \[I64\(([0-9-]+)\)\].*/\1/')

    if [ "$result" = "$expected" ]; then
        printf "[\033[32mPASS\033[0m] %-30s Expected: %-5s Got: %-5s\n" "$base_name" "$expected" "$result"
        PASSED=$((PASSED + 1))
    else
        printf "[\033[31mFAIL\033[0m] %-30s Expected: %-5s Got: %-5s\n" "$base_name" "$expected" "$result"
        FAILED=$((FAILED + 1))
    fi
done

echo "----------------------------------------------------------"
echo "Summary: $PASSED / $TOTAL examples passed."

if [ "$FAILED" -eq 0 ]; then
    echo -e "\033[32mAll examples passed successfully!\033[0m"
    exit 0
else
    echo -e "\033[31mSome examples failed.\033[0m"
    exit 1
fi
