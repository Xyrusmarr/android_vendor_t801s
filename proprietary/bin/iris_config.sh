#! /vendor/bin/sh

iris_config_cmd() {
    data=`irisConfig $*`
    ret=`echo $data | cut -d ' ' -f2`
    result=`echo $data | cut -d ' ' -f4`
    echo $data
    if [ $result -ne 0 ]; then
        echo "do iris cmd $* failed."
        exit 1
    fi
    if [ $ret -lt 0 ]; then
        echo "do iris cmd $* return error."
        exit 1
    fi
}

update=0
success=0
ret=-1
result=-1
retry=10
ver_file=/oempersist/display/inparm_ver
driver_ver=`cat /sys/class/deviceinfo/device_info/iris | cut -d ':' -f3`

if [ -f $ver_file ]; then
    saved_ver=`cat $ver_file`
    if [ $driver_ver != $saved_ver ]; then
        echo "need update"
        update=1
    else
        echo "no need update"
    fi
else
    update=1
fi

if [ $update -eq 1 ]; then
    iris_config_cmd 263 1 0
    while [ $retry -gt 0 ]; do
        sleep 1
        iris_config_cmd 263 0
        if [ $ret -eq 15 ]; then
            success=1
            break
        fi
        let retry=retry-1
    done
    if [ $success -eq 1 ]; then
        # FIXME: check result of apply firmware.
        iris_config_cmd 73 1 0
        echo $driver_ver > $ver_file
    fi
fi

