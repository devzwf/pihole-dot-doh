#!/usr/bin/env bash
    
# configure unbound
# -s (not -f): retry on the next start if a previous download left an empty file
HINTS=/var/lib/unbound/root.hints
if [ ! -s "$HINTS" ]; then
    mkdir -p /var/lib/unbound
    if wget -q -T 10 -O "$HINTS.new" https://www.internic.net/domain/named.root && [ -s "$HINTS.new" ]; then
        mv "$HINTS.new" "$HINTS"
    else
        # unbound refuses to start if the file is missing, an empty one is fine
        rm -f "$HINTS.new"
        touch "$HINTS"
        echo "root.hints download failed, unbound will use its built-in root hints"
    fi
fi

# s6-echo "$(date "+%d.%m.%Y %T") Unbound $(unbound -V | grep "Version") installed"

if [ ! -f /var/log/unbound/unbound.log ]; then
    mkdir -p /var/log/unbound
    touch /var/log/unbound/unbound.log
    chown -R unbound:unbound /var/log/unbound
fi

reserved=12582912
availableMemory=$((1024 * $( (grep MemAvailable /proc/meminfo || grep MemTotal /proc/meminfo) | sed 's/[^0-9]//g' ) ))
memoryLimit=$availableMemory
[ -r /sys/fs/cgroup/memory/memory.limit_in_bytes ] && memoryLimit=$(cat /sys/fs/cgroup/memory/memory.limit_in_bytes | sed 's/[^0-9]//g')
[[ ! -z $memoryLimit && $memoryLimit -gt 0 && $memoryLimit -lt $availableMemory ]] && availableMemory=$memoryLimit
if [ $availableMemory -le $(($reserved * 2)) ]; then
    echo "Not enough memory" >&2
    exit 1
fi
availableMemory=$(($availableMemory - $reserved))
rr_cache_size=$(($availableMemory / 3))
# Use roughly twice as much rrset cache memory as msg cache memory
msg_cache_size=$(($rr_cache_size / 2))
nproc=$(nproc)
export nproc
if [ "$nproc" -gt 1 ]; then
    threads=$((nproc - 1))
    # Calculate base 2 log of the number of processors
    nproc_log=$(perl -e 'printf "%5.5f\n", log($ENV{nproc})/log(2);')

    # Round the logarithm to an integer
    rounded_nproc_log="$(printf '%.*f\n' 0 "$nproc_log")"

    # Set *-slabs to a power of 2 close to the num-threads value.
    # This reduces lock contention.
    slabs=$(( 2 ** rounded_nproc_log ))
else
    threads=1
    slabs=4
fi

if [ ! -f /config/unbound.conf ]; then
    sed \
        -e "s/@MSG_CACHE_SIZE@/${msg_cache_size}/" \
        -e "s/@RR_CACHE_SIZE@/${rr_cache_size}/" \
        -e "s/@THREADS@/${threads}/" \
        -e "s/@SLABS@/${slabs}/" \
        /temp/unbound.conf > /temp/unbound.conf.tmp && mv /temp/unbound.conf.tmp /temp/unbound.conf
fi


IPv6_lower=$(echo "$IPv6" | tr '[:upper:]' '[:lower:]')

if [ "$IPv6_lower" = "true" ]; then
    sed -i '/^\s*do-ip6:/ s/no/yes/' /temp/unbound.conf
    if [ -f /config/unbound.conf ]; then
        sed -i '/^\s*do-ip6:/ s/no/yes/' /config/unbound.conf
    fi
else
    sed -i '/^\s*do-ip6:/ s/yes/no/' /temp/unbound.conf
    if [ -f /config/unbound.conf ]; then
        sed -i '/^\s*do-ip6:/ s/yes/no/' /config/unbound.conf
    fi
fi
