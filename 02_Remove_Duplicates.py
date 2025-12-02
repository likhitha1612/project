# Remove duplicates from a string using a loop (as per PDF instructions)

def remove_duplicates(s):
    seen = set()
    result = ""

    for ch in s:
        if ch not in seen:
            seen.add(ch)
            result += ch
    return result

if __name__ == "__main__":
    # Example input
    user_input = input("Enter a string: ")

    unique = remove_duplicates(user_input)
    print("Unique string:", unique)
