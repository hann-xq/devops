#!/bin/bash

file="$1"

# Parse the file data.md with bash and add to the database by sending a POST HTTP request to the backend end point for goals.

parse_result(){
  local key
  local value

  while read line; do

    awk -F'|' ' NR > 2 && !/^--/ { print $2, $3 } ' | while read key value
       do
        
        key="$key"
        value="$value"
       
        # curl -H 'Content-Type: application/json' \
        #      -d '{ "Key":"$key","Value":"$value"}' \
        #      -X POST \ http://example.com/posts
       
        echo "${key}:${value}"
        done
  done < "$file"
}

parse_result

# Make sure the backend end point is configurable by using environment variables. The script needs to work with input files, so pass `data.md` as an argument to the script.




# The json format in which your need to post the data has to look like this:
# { 
#     "name": "Custom NSE sticker (unique for this year!)",
#     "targetPercentage": 25,
# }

