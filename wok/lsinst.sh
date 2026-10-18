#!/bin/bash
if [[ -z "$1" ]]; then
		  echo "Usage: ${0} <CSD file>"
		  echo "List all instruments in a CSD file."
		  exit 1;
fi

grep -e "^instr" "${1}" | less
