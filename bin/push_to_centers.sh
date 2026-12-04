#!/bin/bash
# Push a version of CliMAF to reference locations at TGCC, IDRIS 
# and LSCE/obelix along with an information file (named 'versions')

# The version is identified by a git branch, tag or commit provided as first argument
version=${1?Please provide a CliMAF version tag}

# The repository used is the one in current directory, except
# if it is provided as second argument
if [ -z $2 ] ; then
    remote_repo=""
else
    remote_repo="--remote=$2"
fi

# The target locations are :
locations="
    senesis@irene-fr.ccc.cea.fr:/ccc/cont003/home/igcmg/igcmg/Tools/climaf
    upe47jz@jean-zay.idris.fr:/gpfswork/rech/psl/commun/Tools/climaf
    ssenesi@obelix:/home/orchideeshare/igcmg/Tools/cesmep/climaf_code
    "
tlocations="
    "

set -e
tarfile=$(mktemp climaf_archive.$version.XXXX.tar)
git archive $remote_repo -o $tarfile --format=tar $version
commit=$(cat $tarfile | git get-tar-commit-id)
for loc in $locations; do
    machine=${loc%:*}
    dir=${loc#*:}
    echo "Pushing to $machine"
    cat $tarfile | \
	ssh $machine "(umask 0002 ; mkdir -p $dir; cd $dir; tar -xf - ; echo $version $commit $(date) >> versions; chmod -R g+w *)" \
	    2> >(grep -v key_.*_blob >&2)
done
rm $tarfile
    
