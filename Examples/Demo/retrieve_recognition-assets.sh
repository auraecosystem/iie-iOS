#!/bin/bash

# MyScript examples recognition assets retriever.
# It should only be used with sample apps.
# Not for commercial use intents.

if [[ $# -eq 0 ]] ; then
    echo "Error: No project root folder argument supplied."
    echo "usage: ./retrieve_recognition-assets.sh path"
    exit 1
fi

ProjectRootFolder=$1
BaseUrl="https://download.myscript.com/iink/recognitionAssets_iink_4.6"
ZipDir="${ProjectRootFolder}/tmp-assets/zips"
ResourcesDir="${ProjectRootFolder}/Resources"

mkdir -p "${ZipDir}"
FirstUnzip=false
[ -d "${ResourcesDir}/recognition-assets" ] || FirstUnzip=true

echo MyScript recognition assets retriever

for ZipName in myscript-iink-recognition-diagram.zip \
               myscript-iink-recognition-raw-content.zip \
               myscript-iink-recognition-raw-content2.zip \
               myscript-iink-recognition-math.zip \
               myscript-iink-recognition-math2.zip \
               myscript-iink-recognition-text-en_US.zip \
               myscript-iink-handwriting-recognition.zip
do
    ZipFile="${ZipDir}/${ZipName}"

    PreviousTimestamp=$(stat -f %m "${ZipFile}" 2>/dev/null)

    # curl -z: download only if newer than the local copy
    # curl -R: keep the server's date upon download
    curl --silent --show-error --fail --location --remove-on-error -R -z "${ZipFile}" -o "${ZipFile}" "${BaseUrl}/${ZipName}"

    if [ "${FirstUnzip}" = true ] || [ "$(stat -f %m "${ZipFile}" 2>/dev/null)" != "${PreviousTimestamp}" ]; then
        unzip -o "${ZipFile}" -d "${ResourcesDir}"
    fi
done
