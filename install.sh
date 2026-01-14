#!/bin/bash

source /etc/os-release
LOCUSER=$ID # Set this variable according to the used distrib: ubuntu debian centos rocky

if [[ -r /etc/profile.d/ifb.sh ]]; then
  source /etc/profile.d/ifb.sh
fi

# Add a motd with usage instruction
MOTD_FNAME=/etc/update-motd.d/99-ifb
cat << EOF > $MOTD_FNAME
#!/bin/bash
echo Welcome to IFB-Biosphere TaxProfiling app!
echo Sylph environment installed
echo to activate it, run: mamba activate sylph
echo 2 Sylph databases for GTDB-226 are located at: /home/ubuntu/data/cloud4sams/biobank/db/sylph/gtdb
echo 2 Sylph databases for GlobDB-226 are located at: /home/ubuntu/data/cloud4sams/biobank/db/sylph/globdb
echo visit https://github.com/bluenote-1577/sylph for more information
echo SingleM environment installed
echo to activate it, run: mamba activate singlem
echo The singleM database for GTDB-226 is located at: /home/ubuntu/data/cloud4sams/biobank/db/singlem/gtdb/S5.4.0.GTDB_r226.metapackage_20250331.smpkg.zb
echo The singleM database for GlobDB-226 is located at: /home/ubuntu/data/cloud4sams/biobank/db/singlem/globdb/GlobDB_r226.metapackage_v1.smpkg
echo visit https://wwood.github.io/singlem/ for more information
echo

EOF
chmod +x /etc/update-motd.d/99-ifb



CONDA_ROOT_PREFIX=${CONDA_ROOT_PREFIX:-/var/lib/miniforge}
# CONDA_ROOT_PREFIX=$( conda info -q --base ) # slipstream client interfere with conda

# Set prefered mamba command...
echo Which mamba command is available ?
SET_CONDA_ROOT_PREFIX="" 
if [ -n "$( command -v micromamba )" ]; then
    MAMBA_BIN=$( command -v micromamba )
    export MAMBA_ROOT_PREFIX=$CONDA_ROOT_PREFIX
    # micromamba expects to find the root prefix set by $MAMBA_ROOT_PREFIX environment variable.
    echo Using micromamba.
elif [ -n "$( command -v mamba )" ]; then
    MAMBA_BIN=$( command -v mamba )
    echo Using mamba.
elif [ -n "$( command -v conda )" ]; then
    MAMBA_BIN=$( command -v conda )
    echo Using conda.
else
    echo Neither mamba nor conda is present, exiting.
    return 1
fi

# Create the environments and install the packages in it
echo "create the sylph environment and install in it the sylph package"
${MAMBA_BIN} create -y -c conda-forge -c bioconda -c defaults -n sylph sylph
echo "create the singleM environment and install in it the singleM package"
${MAMBA_BIN} create -y -n singlem singlem
# configure singleM database path
echo 'export DB_PATH="/home/ubuntu/data/cloud4sams/biobank/db/singlem/S5.4.0.GTDB_r226.metapackage_20250331.smpkg.zb"' >> /home/ubuntu/.bashrc
echo 'export SINGLEM_METAPACKAGE_PATH="${DB_PATH}"' >> /home/ubuntu/.bashrc
source /home/ubuntu/.bashrc


chown -R $LOCUSER $CONDA_ROOT_PREFIX
