root = None
main = None
out  = None

def clear_frame(frame):
    # Iterate through every widget inside the frame
    for widget in frame.winfo_children():
        widget.destroy()  # deleting widget

def clear_main():
    clear_frame(main)
