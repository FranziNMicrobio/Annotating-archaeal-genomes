#!/bin/bash
#Annotating Archaea
#The purpose of this script is to highlight archaea-specialist databases and how to easily annotate your archaeal genomes/MAGs
#A non-hollistic list of archaea-specific KEGG Orthology (KO) numbers is supplied with this script

#This is a generalised script for annotating Archaea and it assumes that all required software is installed as singularity containers
#If you rather want to use the software differently (conda, added to path, etc), please adjust the code accordingly

#The following software is required to run this code (including link to github) & [version this script has been tested on] (GitHub)
#Prokka (https://github.com/tseemann/prokka) & [v1.14.6] (https://github.com/tseemann/prokka)
#blast+ (https://github.com/ncbi/blast_plus_docs) & [v2.3.0] (https://github.com/ncbi/blast_plus_docs)
#kofamscan (https://github.com/takaram/kofam_scan) & [1.3.0] (also used for hmmsearch, https://github.com/takaram/kofam_scan)

#The following additional databases (DB) are required:
#ko_list & profiles (kofamscan)
#All_Arcogs_2018.hmm (https://www.mdpi.com/2075-1729/5/1/818)
#hyddb (https://www.nature.com/articles/srep34212)
    #Unfortunately, at the time of uploading this script, the database platform was offline. Please contact the authors
    #You will need to convert the hydrogenaseDB into a blastDB using makeblastdb (see: https://www.ncbi.nlm.nih.gov/books/NBK569841/)

#First, define paths
Container_PWD="/pathto/containers"
Database_PWD="/pathto/databases"

#Adjust fasta with fna / fa as required

for infile in *.fasta; do              

        #Define genome name, adjust if the .fna file is longer than the genome name
        genomename=$(basename ${infile} .fasta)
        echo "working on ${genomename}"
        
        #Using prokka for gene finding and a first gene annotation
        singularity exec --bind ${Database_PWD},${PWD}:${Container_PWD}/prokka/prokka.sif ${Container_PWD}/prokka/prokka.sif prokka --kingdom Archaea --outdir ${PWD}/${genomename}_prokka_out --prefix ${genomename} $infile
        echo "Done prokka for ${genomename}"
        
        echo "annotating ${genomename}"
        
        #Kofamscan
        singularity exec --bind ${Database_PWD},${PWD}:${Container_PWD}/kofamscan/kofamscan.sif  ${Container_PWD}/kofamscan/kofamscan.sif exec_annotation -o ${PWD}/${genomename}_kofamscan -p ${Database_PWD}/profiles -k ${Database_PWD}/ko_list --cpu 8 -f mapper-one-line --tmp-dir ${genomename}_tmp ./${genomename}_prokka_out/${genomename}.faa
        rm -r ${genomename}_tmp/
        echo "Done kofamscan for ${genomename}"
        
        #Make a new directory for the hydrogenases
        mkdir ${genomename}_HydDB
            #Start the first annotation using the hydrogenase database
            singularity exec --bind ${Database_PWD},${PWD}:${Container_PWD}/blast+/blast+.sif ${Container_PWD}/blast+/blast+.sif blastp -num_threads 8 -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend qseq sstart send evalue bitscore qcovs" -query ./${genomename}_prokka_out/${genomename}.faa -db ${Database_PWD}/HydDB_uniq -out ./${genomename}_HydDB/${genomename}_HydDB-annotations.tsv -evalue 1e-10
            echo "Done hydrogenases for ${genomename}"
        
        #Make a new directory for the arCOGs
        mkdir ${genomename}_arCOGs
            #Start the second annotation using the arCOG hmm profiles
            singularity exec --bind ${Database_PWD},${PWD}:${Container_PWD}/kofamscan/kofamscan.sif ${Container_PWD}/kofamscan/kofamscan.sif hmmsearch --tblout ./${genomename}_arCOGs/${genomename}_sequence-arCOGs.txt -o ./${genomename}_arCOGs/${genomename}_results.txt --domtblout ./${genomename}_arCOGs/${genomename}_domain-arCOGs.txt --notextw ${Database_PWD}/All_Arcogs_2018.hmm ./${genomename}_prokka_out/${genomename}.faa
            echo "Done arCOGs for ${genomename}"
            
done
echo "All done. Hope you find this useful."

