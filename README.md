# **Annotating Archaea**

First time working with archaea? New to bioinformatics? <br /> As opposed to working with bacteria, there are a few tweaks and database biases to be aware of. So, this script is meant to provide an easy option to annotate archaeal genomes using some archaea-specialised databases & a hydrogenase database (https://www.nature.com/articles/srep34212) because from my experience, they are not easily picked up using other methods.

This script assumes that you have access to the following software installed as singularity containers (https://docs.sylabs.io/guides/3.5/user-guide/introduction.html) but a conda environment would also work but you will need to adjust your script.

You will also need a folder _databases_ with the following files ko_list & profiles (for kofamscan), All_Arcogs_2018.hmm (https://www.mdpi.com/2075-1729/5/1/818) and all blastDB database files for the HydDB (https://www.nature.com/articles/srep34212).


To run, download the script and run as a bash script:

`bash AnnotatingArchaea.sh`


### Working with the output files ###

Once done, you can look at your annotation files. 

To remove false positive hydrogenase detections, I recommend filtering the results by query coverage (>=40), query length (>=40 aa), and percent identity (>=60) as done here:

_Greening C., Biswas A., Carere C.R., Jackson C.J., Taylor M.C., Stott M.B., Cook G.M., and Morales S.E. Genomic and metagenomic surveys of hydrogenase distribution indicate H2 is a widely utilised energy source for microbial growth and survival. The ISME Journal 2016;10:761-77. https://doi.org/10.1038/ismej.2015.153_

The header of the output file is the following:
_qseqid sseqid pident length mismatch gapopen qstart qend qseq sstart send evalue bitscore qcovs_

In the kofamscan output file, you might want to look at some archaea-specific genes, such as archaeal flagellar for motility. Software like KEGG-decoder (https://github.com/bjtully/BioData/blob/master/KEGGDecoder/) is good to summarise the functional potential in your genomes but it does only look at bacterial flagellar, so instead: have a look at the genes below.

#In kofamscan output, you might want to look at:
#K07327	flaD; archaeal flagellar protein FlaD <br />
#K07328	flaE; archaeal flagellar protein FlaE <br />
#K07329	flaF; archaeal flagellar protein FlaF <br />
#K07330	flaG; archaeal flagellar protein FlaG <br />
#K07331	flaH; archaeal flagellar protein FlaH <br />
#K07332	flaI; archaeal flagellar protein FlaI <br />
#K07333	flaJ; archaeal flagellar protein FlaJ <br />
#K07822	flaC; archaeal flagellar protein FlaC <br />
#K22447 cct, ths; archaeal chaperonin
