#!/usr/bin/env bash
#
# setup.feature-mlog-logger is the shipper a host takes to send into an MLOG store.
# It is required by its role name, keeps its credentials closed, and leaves one
# shipper running on the host.

set -u

packageRoot="$( cd "$( dirname "$0" )/.." && pwd )"
projectFile="$packageRoot/project.inf"
installFile="$packageRoot/host/install/common-mlog-logger.install.txt"
failCount=0

check() {
	if eval "$2" ; then
		echo "ok   $1"
	else
		echo "FAIL $1"
		failCount=$(( failCount + 1 ))
	fi
}

check "provides its role name" 'grep -q "^[[:space:]]*standard/setup.feature-mlog-logger" "$projectFile"'
check "writes the credentials file closed from the start" 'grep -q "umask 077" "$installFile"'
check "warns when a sink is not set" 'grep -q "VLOGS_HOST is not set" "$installFile" && grep -q "VMETRICS_HOST is not set" "$installFile"'
check "stops any other fluent-bit service" 'grep -q "/usr/local/etc/rc.d/\*fluent\*bit" "$installFile"'
check "removes an older collector schedule" 'grep -q "/usr/local/etc/cron.d/\*-fluent-bit-collector" "$installFile"'
check "the install fragment parses" 'bash -n "$installFile"'
check "the service script parses" 'sh -n "$packageRoot"/data/os-services-rc.d/*fluent-bit'
for commandFile in "$packageRoot"/data/os-commands/* ; do
	check "${commandFile##*/} parses" "bash -n '$commandFile'"
done
check "client status is shipped" '[ -x "$packageRoot/data/os-commands/mlog-client-status" ]'
check "client restart is shipped" '[ -x "$packageRoot/data/os-commands/mlog-client-restart" ]'
check "client status checks the shipper service" 'grep -q "mdci-fluent-bit" "$packageRoot/data/os-commands/mlog-client-status" && grep -q "systemctl is-active --quiet" "$packageRoot/data/os-commands/mlog-client-status"'
check "client status checks the installed environment" 'grep -q "VLOGS_HOST" "$packageRoot/data/os-commands/mlog-client-status" && grep -q "VMETRICS_HOST" "$packageRoot/data/os-commands/mlog-client-status"'
for scheduledCommand in $( grep -ohE '/usr/local/sbin/[A-Za-z0-9._-]+' "$packageRoot"/data/cron.d/* ) ; do
	check "cron runs a shipped command: ${scheduledCommand##*/}" "[ -f '$packageRoot/data/os-commands/${scheduledCommand##*/}' ]"
done

## the loop itself, run against a folder of stand-in services
workDir="$( mktemp -d "$packageRoot/.test.XXXXXX" )" || exit 1
trap 'rm -rf -- "$workDir"' EXIT
mkdir -p "$workDir/usr/local/etc/rc.d" "$workDir/usr/local/etc/cron.d" "$workDir/bin"
: > "$workDir/usr/local/etc/rc.d/fluent-bit" ; : > "$workDir/usr/local/etc/rc.d/old-fluent-bit" ; : > "$workDir/usr/local/etc/rc.d/mdci-fluent-bit"
: > "$workDir/usr/local/etc/cron.d/old-fluent-bit-collector" ; : > "$workDir/usr/local/etc/cron.d/mdci-fluent-bit-collector"
printf '#!/bin/sh\necho "service $*" >> "%s"\n' "$workDir/calls" > "$workDir/bin/service"
printf '#!/bin/sh\necho "sysrc $*" >> "%s"\n' "$workDir/calls" > "$workDir/bin/sysrc"
chmod +x "$workDir/bin/service" "$workDir/bin/sysrc"
sed -n '/## one shipper on the host/,/## end of one shipper/p' "$installFile" | sed "s|/usr/local/etc/|$workDir/usr/local/etc/|g" > "$workDir/loop.sh"
check "the one-shipper block is found" '[ -s "$workDir/loop.sh" ]'
PATH="$workDir/bin:$PATH" bash -e "$workDir/loop.sh" > /dev/null 2>&1
check "it disables the other services" 'grep -q "sysrc -xi old_fluent_bit_enable" "$workDir/calls" && grep -q "sysrc -xi fluent_bit_enable" "$workDir/calls"'
check "it leaves its own service alone" '! grep -q "mdci-fluent-bit\|mdci_fluent_bit" "$workDir/calls"'
check "it removes only the older schedule" '[ ! -e "$workDir/usr/local/etc/cron.d/old-fluent-bit-collector" ] && [ -e "$workDir/usr/local/etc/cron.d/mdci-fluent-bit-collector" ]'

check "a disabled service is not restarted" 'grep -q "FLUENTBIT_ENABLE:-YES}\" = NO ] || service mdci-fluent-bit restart" "$installFile" && grep -q "NODE_EXPORTER_ENABLE:-YES}\" = NO ] || service node_exporter restart" "$installFile"'
check "the sudo rule restarts the service that runs on FreeBSD" 'grep -q "NOPASSWD: /usr/sbin/service mdci-fluent-bit restart" "$installFile"'

## the converter, on the shortest key it accepts
printf '{\n"uptime.integer": "5"\n}\n' | OUTPUT_DIR="$workDir/metrics" sh "$packageRoot/data/os-commands/mdci-convert-to-prometheus" short > /dev/null 2>&1
check "the converter publishes a two-part key" 'grep -q "uptime" "$workDir/metrics/short.prom"'

echo "$failCount failed"
[ "$failCount" = 0 ]
