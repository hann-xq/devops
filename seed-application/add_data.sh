#!/bin/bash

# Parse the file data.md with bash and add to the database by sending a POST HTTP request to the backend end point for goals.
# Make sure the backend end point is configurable by using environment variables. The script needs to work with input files, so pass `data.md` as an argument to the script.

file="$1"

send_post_request(){
 
  local name="$1"
  local targetPercentage="$2"
  local clean_target_percentage=$(echo "$targetPercentage" | awk '{print 0+$1}')
  
  json_string=$(
  jq --null-input \
    --arg name "${name}" \
    --argjson targetPercentage "${clean_target_percentage}" \
    '{name: $name, targetPercentage: $targetPercentage}'
   )
  
     curl \
                 "http://localhost:8000/api/goals" \
                --request POST \
                --header 'Content-Type: application/json' \
                --data "$json_string" 
}

proccess__data(){
  local name
  local targetPercentage

  while read line; do
    awk -F'|' ' NR > 1 && !/^--/ { print $2, $3 } ' | while read key value
       do
        
        key="$key"
        value="$value"
       
       if [ "$key" == "goal" ]; then
            name=$value
            send_post_request "$name" "$targetPercentage"

        elif [ "$key" == "target" ]; then
            targetPercentage=$value
        fi       
        
        done
  done < "$file"
}

proccess__data

