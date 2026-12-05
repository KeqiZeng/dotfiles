function load_api_keys --description "Load API keys from a KEY=value env file"
    set -l env_file $argv[1]

    if test -z "$env_file"
        return 1
    end

    if not test -f "$env_file"
        return 0
    end

    for line in (string split \n -- (string collect < "$env_file"))
        set -l trimmed (string trim -- "$line")

        if test -z "$trimmed"
            continue
        end

        if string match -qr '^#' -- "$trimmed"
            continue
        end

        if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*=' -- "$trimmed"
            continue
        end

        set -l parts (string split -m 1 '=' -- "$trimmed")
        set -l key $parts[1]
        set -l value $parts[2]

        set -gx $key $value
    end
end
