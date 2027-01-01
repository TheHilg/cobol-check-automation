#!/bin/bash
# mainframe_operations.sh

# Set up environment
export PATH=$PATH:/usr/lpp/java/J8.0_64/bin
export JAVA_HOME=/usr/lpp/java/J8.0_64
export PATH=$PATH:/usr/lpp/zowe/cli/node/bin

# Check Java availability
java -version

# Use the username from the environment (passed by the workflow)
LOWERCASE_USERNAME=$(echo "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')

# Change to the absolute path where the files were uploaded
cd "/z/$LOWERCASE_USERNAME/cobolcheck" || exit 1
echo "Changed to $(pwd)"
ls -al

# Function to run cobolcheck and copy files
run_cobolcheck() {
  program=$1
  echo "Running cobolcheck for $program"

  # Remove previous output file to avoid copying stale results
  rm -f testruns/CC##99.CBL

  # Run cobolcheck via Java JAR in bin/
  java -jar bin/cobol-check-0.2.19.jar -p "$program"
  echo "Cobolcheck execution completed for $program (exceptions may have occurred)"

  # Check if testruns/CC##99.CBL was created
  if [ -f "testruns/CC##99.CBL" ]; then
    if cp testruns/CC##99.CBL "//'${ZOWE_USERNAME}.CBL($program)'"; then
      echo "Copied testruns/CC##99.CBL to ${ZOWE_USERNAME}.CBL($program)"
    else
      echo "Failed to copy testruns/CC##99.CBL to ${ZOWE_USERNAME}.CBL($program)"
    fi
  else
    echo "CC##99.CBL not found for $program"
  fi

  # Copy the JCL file if it exists
  if [ -f "${program}.JCL" ]; then
    if cp "${program}.JCL" "//'${ZOWE_USERNAME}.JCL($program)'"; then
      echo "Copied ${program}.JCL to ${ZOWE_USERNAME}.JCL($program)"
    else
      echo "Failed to copy ${program}.JCL to ${ZOWE_USERNAME}.JCL($program)"
    fi
  else
    echo "${program}.JCL not found"
  fi
}

# Run for each program
for program in NUMBERS EMPPAY DEPTPAY; do
  run_cobolcheck "$program"
done

echo "Mainframe operations completed"
