#!/bin/sh

# tf tenant <init|plan|apply|output|set> ...: dispatch to the tf-tenant-<subcmd> scripts.
zz-dispatch $0 "$@"
