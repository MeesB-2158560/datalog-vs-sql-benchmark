#!/usr/bin/env bash
#!/usr/bin/env bash

# Header
echo "Timestamp,CPU_Usage(%),RAM_Used(MB)" >> system_usage.log

while true; do
    # 1. Get exact current CPU usage using top (matches htop closely)
    # This grabs the idle percentage from top, then subtracts from 100
    cpu_use=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print int($1)}')

    # 2. Calculate RAM Used: Total minus Available
    ram_total=$(free -m | grep "Mem:" | awk '{print $2}')
    ram_avail=$(free -m | grep "Mem:" | awk '{print $7}')
    ram_used=$((ram_total - ram_avail))
    
    # Log the active usage
    echo "$(date '+%Y-%m-%d %H:%M:%S'),${cpu_use},${ram_used}" >> system_usage.log
    
    sleep 1
done

