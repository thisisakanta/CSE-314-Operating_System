#!/usr/bin/bash

checkForValidity() {
    case "$1" in
       1) 
          if [[ "$2" == "true"   ||  "$2" == "false" ]]; then
            useArchive=$2;
            echo "1"
          else
            echo "The Use archieve format is not valid"
            exit 1
          fi
          ;;
       2) 
            echo "$2"
            read -r -a wordsArc <<< "$2"
            for word in "${wordsArc[@]}"; do
                if [[ "$word" = "zip"  ||  "$word" = "tar"  ||  "$word" = "rar" ]]; then
                    continue
                else
                    
                    echo "The archieve format is not valid"
                    exit 1
                fi
            done
            echo "1"
            ;;
        3)
            
            read -r -a wordsLan <<< "$2"
            for word in "${wordsLan[@]}"; do
                
                if [[ "$word" = "c"  ||  "$word" = "cpp"  ||  "$word" = "python"  ||  "$word" = "sh" ]]; then
                    continue;
                else
                    echo "The programming language is not valid"
                    exit 1
                fi
            done
            ;;
        4)
            total=$2
            echo "marks $total"
            echo "1"
            ;;
        5)
            mis_penalty=$2
            echo "mis_penaly $mis_penalty"
            echo "1"
            ;;
        7)
            read -r -a words <<< "$2"
            starting_id="${words[0]}"
            ending_id="${words[1]}"
            length=${#words[@]}
            if [[ "$length" -ne 2 ]]; then
                echo "Two number has not provided for number range ar 7th line"
                exit 1
            fi

            echo "1"
            ;;
        8)
            expected_output_file=$2
            echo "1"
            ;;
        9)
            penalty_of_violation=$2
            echo "penal $penalty_of_violation"
            echo "1"
            ;;
        10)
            plagiarism_file=$2
            echo "plag $2"
            echo "1"
            ;;
        11)
            penalty_of_plagiarism=$(($2 * $total / 100))
            echo "1"
            ;;
        *)
            echo "1"
            ;;
    esac
           
}
unarchive_file(){
    local file=$1
    echo "$1"
    case "$file" in
        *.zip) 
            unzip "$file" -d "$working_dir/temp"
            ;;
        *.tar)
            tar -xvf "$file" -C "$working_dir/temp" 
            ;;
        *.rar)
            
            unrar x "$file" "$working_dir/temp"
            ;;
        *)
            
            return 1
            ;;
    esac
}
execute_file(){
    local file="$1"
    local folder="$2"
    local fileName=$(basename "$file")
    local studentId="${fileName%.*}_output"
    local output_file="$folder/$studentId.txt"
    echo "$file"
    echo "$folder"
    echo "$output_file"

    case "$file" in
        *.c)
            gcc "$file" -o "$folder/a.out" 2> "$output_file" && chmod +x "$folder/a.out" && "$folder/a.out" >> "$output_file" 
            ;;
        *.cpp)
            g++ "$file" -o "$folder/a.out" 2> "$output_file" && chmod +x "$folder/a.out" && "$folder/a.out" >> "$output_file" 
            ;;
        *.py)
            python3 "$file" > "$output_file" 
            ;;
        *.sh)
            bash "$file" > "$output_file" 
            ;;
        *)
            echo "Unsupported file type"
            ;;
    esac
}



if [ -z "$2" ]; then
   echo "$0"
   exit 1
fi


input_file="$2"
lines=$(wc -l < $input_file)


if [ "$lines" -ne 11 ]; then
    echo "invalid file format"
    exit 1
fi


while IFS= read -r line; do
    ((count++))
    line=$(echo "$line" | tr -d '\r' | tr -d '\n')
    if [ $count -eq 6 ]; then
        working_dir=$(echo "$line" | xargs);
        if [[ -d "./$working_dir" ]];then
            echo "found"
        else
            echo "The working directory not found"
            exit 1
        fi

    elif [ $count -eq 10 ]; then
        plag_Dir=$line;
    fi
    checkForValidity $count "$line"
done < "$input_file"

working_dir=$(echo "$working_dir" | tr -d '\r')
echo "working $working_dir"
echo "id,marks,marks_deducted,total_marks,remarks" > $working_dir/marks.csv

checkLanguage() {
    local file="$1"
    local fileName=$(basename "$file")
    filename=$(echo "$filename" | tr -d '\r' | tr -d '\n' | xargs)
    local ext="${fileName##*.}"
    if [[ $ext = "py" ]];then
        ext="python"
    fi
    for word in "${wordsLan[@]}"; do    
        if [[ "$word" == "$ext" ]]; then
            echo "ok"
            return 0
    
        fi
    done
    echo "not_ok"
    return 0
     
}
output_file_check(){

    local file="$1"
    while IFS= read -r line; do
        line=$(echo "$line" | tr -d '\r')
         if ! grep -Fxq "$line" "$expected_output_file" ; then
            ((notMatch++))
            echo "$line"
        fi   
    done < "$file"
}
plagiarism_detec(){
    plagiarism_file=$(echo "$plagiarism_file" | tr -d '\r')
    while IFS= read -r line; do
        line=$(echo "$line" | tr -d '\r')
        if [ "$line" == "$id" ]; then
            remarks+=("plagiarism_detec")
            total_marks=-100
            return 0
        fi   
    done < "$plagiarism_file"
    echo "false"
    return 0
}
markCalc(){

    marks=$(($total-($notMatch*$mis_penalty)))
    echo "m $marks"
    echo "r $result"
    echo "u $useArchiveCheck"
    echo "i $issues"
    if [[ $result = "not_ok" || $useArchiveCheck = "true" || $issues = "true" ]]; then
        marks=0
    fi
    marks_deducted=$(($penalty_of_violation*$violation))
    total_marks=$(($marks-$marks_deducted))
    echo "$marks"
    echo "$marks_deducted"
    echo "$total_marks"
    echo "$mis_penalty"
    echo "$notMatch"
    echo "$total"
}

checkForArc(){

    for word in "${wordsArc[@]}"; do
        if [[ "$word" = "$1" ]]; then
            echo "true"
            return 0
        fi
    done
    echo "false"
    return 0
            

}

if [[ -d "$working_dir/issues" ]]; then
    rm -rf "$working_dirt/issues"
else
    mkdir -p "$working_dir/issues"
fi

if [[ -d "$working_dir/checked" ]]; then
    rm -rf "$working_dirt/checked"/*
else
    mkdir -p "$working_dir/checked"
fi


for((id=$starting_id;id<=$ending_id;id++))
do
    remarks=()
    notMatch=0
    marks=0
    marks_deducted=0
    total_marks=0
    violation=0
    fold_="$working_dir/$id"
    fold_=$(echo "$fold_" | tr -d '\r')
    pl_check="false"
    result="ok"
    useArchiveCheck=false;
    issues="false"
    if [ -d "$fold_" ];then
        
        remarks+=("case #1")
        ((violation++))
        file=$(find "$fold_" -type f| head -n 1)
        file=$(echo "$file" | tr -d '\r' | tr -d '\n')
        fileName=$(basename "$file")
        studentId="${fileName%.*}_output"
        output_file="$fold_/$studentId.txt"
        result=$(checkLanguage $file)
        if [ $result = "not_ok" ]; then
            remarks+=("case #3")
            ((violation++))
            issues="true"
        else
            execute_file $file $fold_
            output_file_check $output_file
        fi
        markCalc
        plagiarism_detec $id
        # echo "pl check $pl_check"
        # if [[ $pl_check == "true" ]]; then
        #     remarks+=("plagiarism_detec")
        #     total_marks=-100
        # fi
        
        echo "$id,$marks,$marks_deducted,$total_marks,$remarks" >> "$working_dir/marks.csv"
        if [[ $issues = "true" ]]; then
            mv "$fold_" "$working_dir/issues"
        else
            mv "$fold_" "$working_dir/checked" 

        fi
        
    elif [[ -f "$fold_.zip" ||  -f "$fold_.tar"  ||  -f "$fold_.rar" ]]; then
        
        temp=$(ls "$fold_"* 2>/dev/null)
        echo "$temp"
        ext="${temp##*.}"
        echo "g $ext"
        acceptedArchive=$(checkForArc $ext)
        echo "t $acceptedArchive"
        if [[ $useArchive = "false" || $acceptedArchive = "false" ]]; then
            echo "i am in"
            useArchiveCheck=true;
            remarks+=("case #2")
            ((violation++))
            issues="true"
        fi
        
        mkdir "$working_dir/temp"
        unarchive_file "$fold_".*
        checkFile=$(find "$working_dir/temp" -type f| head -n 1)
        checkFile=$(echo "$checkFile" | tr -d '\r' | tr -d '\n')
        echo "checkFile: $checkFile"
        checkFolder="${checkFile%/*}"
        echo "checkFolder: $checkFolder"
        base_path=$(basename "$checkFolder")
        base_path=$(echo "$base_path" | tr -d '\r' | tr -d '\n')
        id=$(echo "$id" | tr -d '\r' | tr -d '\n')

        echo "basePath: $base_path"
        echo "id $id"
        mkdir "$working_dir/$id"
        mv "$checkFile" "$working_dir/$id"
        file=$(find "$fold_" -type f| head -n 1)
        fileName=$(basename "$file")
        studentId="${fileName%.*}_output"
        output_file="$fold_/$studentId.txt"
        
        if [[ $base_path != $id ]]; then
            echo "not equal"
            remarks+=("case #4")
            ((violation++))
        fi
        result=$(checkLanguage $checkFile)
        if [[ $result = "not_ok" ]]; then
            remarks+=("case #3")
            ((violation++))
            issues="true"
        fi
        if [[ $acceptedArchive = "true" ]]; then
            execute_file $file $fold_
            output_file_check $output_file
            echo "violation $violation"
        fi
        
        echo "iss $issues"
        markCalc
        plagiarism_detec $id
        # pl_check=$(echo "$pl_check" | tr -d '\r' | tr -d '\n' | xargs)
        # if [[ $pl_check == "true" ]]; then
        #     echo "why you are not entering"
        #     remarks+=("plagiarism_detec")
        #     total_marks=-100
        # fi
       
        echo "$id,$marks,$marks_deducted,$total_marks,$remarks" >> "$working_dir/marks.csv"
        
        rm -r "$working_dir/temp"
        
        if [[ $issues = "true" ]]; then
            mv "$fold_" "$working_dir/issues"
        else
            mv "$fold_" "$working_dir/checked" 

        fi

        

    
    elif [[ -f "$fold_.c" ||  -f "$fold_.cpp"  ||  -f "$fold_.py" || -f "$fold_.sh" ]]; then
        
        if [[ $useArchive = "true" ]]; then
            useArchiveCheck=true
            remarks+=("case #2")
            ((violation++))
            issues="true"
        fi
        
        mkdir -p "$fold_"
        chmod +x "$fold_".*
        mv "$fold_".* "$fold_"
        file=$(find "$fold_" -type f| head -n 1)
        echo "$file"
        file=$(echo "$file" | tr -d '\r' | tr -d '\n')
        fileName=$(basename "$file")
        result=$(checkLanguage $file)
        echo "$result"
        result=$(echo "$result" | tr -d '\r' | tr -d '\n' | xargs)
        if [[ $result = "not_ok" ]]; then
            remarks+=("case #3")
            ((violation++))
            issues="true"
        else
            studentId="${fileName%.*}_output"
            output_file="$fold_/$studentId.txt"
            execute_file $file $fold_
            output_file_check $output_file
        fi
        markCalc
        plagiarism_detec $id
 
        echo "$id,$marks,$marks_deducted,$total_marks,$remarks" >> "$working_dir/marks.csv"

        if [[ $issues = "true" ]]; then
            mv "$fold_" "$working_dir/issues"
        else
            mv "$fold_" "$working_dir/checked" 
        fi
        
    elif [[ -f "$fold_".* ]]; then
        result="not_ok"
        remarks+=("case #3")
        markCalc
        plagiarism_detec $id
        issues="true"
   
         echo "$id,$marks,$marks_deducted,$total_marks,$remarks" >> "$working_dir/marks.csv"
        if [[ $issues = "true" ]]; then
            mv "$fold_" "$working_dir/issues"
        else
            mv "$fold_" "$working_dir/checked" 
        fi
    else
        echo "$id,,,,"No submission" ">> "$working_dir/marks.csv"
    fi

done

 

