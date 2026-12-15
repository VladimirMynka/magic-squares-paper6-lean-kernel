#!/bin/sh
set -eu
echo 'import DeepKernelCert.MainTheorems'
awk '/^namespace / {ns=$2} /^theorem / {print "#print axioms " ns "." $2}' DeepKernelCert/*.lean
