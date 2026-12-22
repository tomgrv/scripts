#!/bin/sh
set -e

. zz-colors

eval $(
    zz-args "Normalize JSON according to schema" $0 "$@" <<help
        w -         write       write normalized json to original file
        t tabSize   tabSize     tab size for indentation
        c -         cache       allow caching of schema validation map
        a -         allow       allow additional properties at root level
        d -         debug       debug output
        f fallback  fallback    fallback schema to use if none found locally
        l local     local       infer schema in <local> folder from json file name (x.y.json => <local>/y.schema.json)
        i -         import      infer on schema store if nothing found locally (x.y.json => "y" on schema store)
        s schema    schema      schema to use for normalization
        + files     files       jsons to normalize

help
)

if [ -z "$files" ] || [ "$files" = "-" ] || [ "$files" = "/dev/stdin" ]; then

    if [ -n "$write" ]; then
        zz-log e "Cannot write to stdin. Please unset -w option" && exit 1
    fi

    cat /dev/stdin >/tmp/$$.json
    files="/tmp/$$.json"
fi

for file in $files; do

    if ! [ -s "$file" ]; then
        zz-log e "File {U $file} not found" && continue
    fi

    zz-log i "Normalizing {U $file}..."
    list=$(json-validate ${allow:+-a} ${cache:+-c} ${debug:+-d} ${fallback:+-f "$fallback"} ${local:+-l "$local"} ${import:+-i} ${schema:+-s"$schema"} $file)

    if [ -z "$list" ]; then
        zz-log e "{U $file} not valid, cannot normalize" && exit 1
    fi

    if [ -z "$tabSize" ]; then
        tabSize=$(head -n 2 "$file" | tail -n 1 | sed 's/^\( *\).*/\1/' | tr -d '\n' | wc -c)
        if [ -z "$tabSize" ]; then
            tabSize=2
        fi
    fi

    zz-log i "Tab size: $tabSize"

    script='def xpath($ary):
            . as $in
            | if ($ary|length) == 0 then null
                else $ary[0] as $k
                    | if $k == []
                        then range(0;length) as $i | $in[$i] | xpath($ary[1:]) | [$i] + .
                        else .[$k] | xpath($ary[1:]) | [$k] + .
                        end
                end;
        def paths($ary): $ary[] as $path | xpath($path);
        def traverse($paths):
            . as $in
            | reduce paths($paths) as $p
                (null; setpath($p; $in
                            | getpath($p)
                            | if type == "object" then with_entries(.key |= .)
                            | to_entries
                            | sort_by(.key)
                            | from_entries else . end
                        )
                );'

    printf '%s\n' "$list" | sed 's/^\(.*\)$/path(\1)/' | paste -sd, - | jq "$script traverse([$(cat)])" $file >/tmp/$$.norm

    if [ -s /tmp/$$.norm ]; then
        if [ -z "$write" ]; then
            jq -M --indent ${tabSize:-2} . /tmp/$$.norm
        else
            jq -M --indent ${tabSize:-4} . /tmp/$$.norm >$file
        fi
        zz-log s "File {U $file} normalized"
    else
        zz-log e "File {U $file} not normalized"
    fi

    rm -f /tmp/$$.*
done
