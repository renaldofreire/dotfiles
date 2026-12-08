#!/bin/bash
# Monitor watcher - detects display changes and reconfigures Qtile

# Function to check if monitor is connected (using output name DP-3)
check_monitor() {
    xrandr | grep -q "DP-3 connected"
}

# Function to trigger qtile reconfigure
reconfigure_qtile() {
    qtile cmd-obj -o cmd -f reconfigure_screens 2>/dev/null || \
    qtile cmd-obj -o cmd -f restart 2>/dev/null
}

# Initial state
LAST_STATE=$(check_monitor && echo "connected" || echo "disconnected")

echo "Monitor watcher started. Monitoring for DP-3..."

while true; do
    sleep 2
    CURRENT_STATE=$(check_monitor && echo "connected" || echo "disconnected")
    
    if [ "$CURRENT_STATE" != "$LAST_STATE" ]; then
        echo "Monitor state changed: $LAST_STATE -> $CURRENT_STATE"
        sleep 2  # Wait for monitor to stabilize
        reconfigure_qtile
        LAST_STATE="$CURRENT_STATE"
    fi
done
