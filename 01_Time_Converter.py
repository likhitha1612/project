import sys

def convert_minutes(total_minutes):
    total_minutes = int(total_minutes)

    hours = total_minutes // 60
    minutes = total_minutes % 60

    hr_text = f"{hours} hr" if hours == 1 else f"{hours} hrs"
    min_text = f"{minutes} minute" if minutes == 1 else f"{minutes} minutes"

    if hours > 0 and minutes > 0:
        return f"{hr_text} {min_text}"
    elif hours > 0:
        return hr_text
    else:
        return min_text

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Please provide minutes. Example: python 01_Time_Converter.py 130")
    else:
        print(convert_minutes(sys.argv[1]))
