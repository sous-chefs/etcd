# frozen_string_literal: true

property :etcd_bin_prefix, String, default: '/usr/bin', regex: %r{\A(?!.* / \.\.? (?:/|\z)) (?:/[a-zA-Z0-9_.+-]+)+ /?\z}x, desired_state: false
