###############################################################################

# TP3 - décompte d'instructions
# Alena Tsikhanovich (Groupe 11) - TSIX12345678
# Love-Mary Victor (Groupe 11) - VICL12599701
# Sami Lies Mouzai (Groupe 11) - MOUS27039501
#
# Ce programme par les instructions entre les libellés début et fin afin de
# les classer en fonction de leur type. 
# 
# Choix de conception : Utilisation d'une fouille dichotomique pour détecter
# la position d’insertion de chaque type d’instruction, 
# puis met à jour le dictionnaire en conservant les éléments triés.
#
#
# Limites connues :
# - Limités aux instructions dans le programme.
# - Pas plus de 2 octets en terme de nombre pour chaque compte d'instruction.
# - Pas plus que 8 clés uniques tel que le programme est écrit.

##############################################################################



.data
	# Appels systèmes RARS utilisés
	.eqv PrintChar,		11
	.eqv PrintString,	4
	.eqv PrintInt,	 	1
	.eqv PrintIntEx, 	34
	.eqv ReadInt, 		5
	.eqv ReadChar, 		12
	.eqv Exit, 		10
	.eqv Sbrk, 		9
	
	#Structure du dictionnaire d'instructions
	.eqv t_dict, 		4 		# taille d'un dict en octets
	.eqv t_cle, 		0		# champ `cle unique` (char - byte)
	.eqv compte,	 	2 		# champ `position` (halfword)

	.eqv MASK_OPCODE	0x7F
	.eqv MASK_PRIM, 	0x30 		# Les 2 premiers octets de l'opcode
	.eqv MASK_SEC,  	0x0F		# Les 4 derniers octets de l'opcode
	.eqv MASK_COND		0xF80		# Les bits entre 7 et 11 inclusivement (champ rd)
	.eqv NOMBRE_INDEX	8

	# Les valeurs lorsqu'on masque les opcodes des différents types d'instructions
	.eqv ARITH_R, 		0x33
	.eqv ARITH_R_KEY,	3
	.eqv ARITH_I, 		0x13
	.eqv ARITH_LUI,		0X37
	.eqv ARITH_AUIPC, 	0x17
	.eqv ARITH_I_KEY	1

	.eqv LOAD,   	 	0x03
	.eqv LOAD_KEY		0
	.eqv STORE,  	 	0x23
	.eqv STORE_KEY		2
	.eqv BRANCH_COND,	0x63
	.eqv BRANCH_COND_KEY	6
	.eqv BRANCH_CALL,	0x6F
	.eqv BRANCH_CALL_KEY	5
	.eqv BRANCH_RET,	0x67
	.eqv BRANCH_RET_KEY	4
	.eqv ENV,     		0x73
	.eqv ENV_KEY		7
	

debutStr:	.string 	"début "
finStr: 	.string 	" fin "
tailleStr:	.string 	" taille "
sautLigne:	.string 	"\n"
totalStr:	.string		"total "
ALUStr:		.string		"ALU "
immediateStr:	.string		" immédiate "
registreStr:	.string		" registre "
memoireStr:	.string		"memoire "
ldStr:		.string		" ld "
stStr:		.string		" st "
branchStr: 	.string		"branchements "
condStr: 	.string		" conditionnels "
incondStr:	.string		" inconditionnels "
appelsStr:	.string		" appels "
retoursStr:	.string		" retours "
ecallsStr:	.string		"ecalls "



.text



# -------- MACRO --------



 .macro test_opcode(%a, %b)
	 	andi 	t0, a0, MASK_OPCODE	
	 	addi 	a2, t0, -%a
	 	bnez 	a2, fin_test 	

	definir_cle_unique:
	 	li   	a0, %b
	 	
	 	ret

 	fin_test: 

.end_macro



.macro affichage_compte(%a, %b, %c)
	li 	a7, PrintString
	la 	a0, %a 			#String
	ecall
	
	mv 	a0, %b 			# Registre du contenu
	li 	a7, %c			# Print

	ecall

.end_macro


.macro affichage_str(%a)
	li		a7, PrintString
	la		a0, %a

	ecall

.end_macro


.macro ajoute_stats(%a, %b)
	li 	t0, %a 			#KEY, index dans le dictionnaire
	slli	t0, t0, 2
	add	t0, t0, s0		# addresse du dictionnaire pour clé courante
	lh	%b, compte(t0)		# nombre d'instructions

.end_macro


j 	fin				# Commencer le programme sans lire les instructions à décoder


debut:
	addi 	t0, zero, 5    		# key = 1 (arithI)
    	add  	t1, t0, t0     		# key = 3 (arithR)
    	sw   	t1, 0(sp)      		# key = 2 (store)

	addi 	t0, zero, 5          	# arithmétique immédiat
	mul	t0, t0, zero		# arithmétique registre
	add  	t1, t0, t0           	# arithmétique registre
	lui  	t2, 0x12345          	# arithmétique (lui)
	auipc 	t3, 0                	# arithmétique (auipc)

	lw   	t4, 0(sp)            	# load
	sw   	t4, 8(sp)            	# store

	beq  	t0, t1, etiquette1   	# branchement conditionnel
	bne  	t0, t2, etiquette2   	# branchement conditionnel
	
	jal  	x0, etiquette3      	# branchement inconditionnel (goto: rd=x0)


etiquette1:
    	jal  	ra, sousprog         	# appel (rd=ra != 0)


etiquette2:
	li	a7, 1

    	ecall                     	# appel système


etiquette3:
    	addi 	a0, a0, 1            	# arithmétique immédiat


sousprog:
        la	ra, fin
    	jalr 	x0, 0(ra)            	# retour


fin:
	# Définir le tableau taille 8 du dictionnaire dans le heap
	li 	t0, t_dict
	li 	t1, NOMBRE_INDEX
	mul 	a0, t0, t1 
	li 	a7, Sbrk
	ecall

	mv 	s0, a0 		# Addresse du tableau (dictionnaire)
	la 	s1, debut  	# Pointeur courant
	la 	s2, fin 	# Arrêt de lecture des instructions
	sub	t0, s2, s1	# Nombre d'instructions = ( Fin - début ) / 4
	srli 	t0, t0, 2

	# Imprimer le début, la fin et le nombre d'instructions	
	affichage_compte	(debutStr, 	s1, 	PrintIntEx)
	affichage_compte	(finStr, 	s2,	PrintIntEx)
	affichage_compte	(tailleStr, 	t0, 	PrintInt)


boucle: 
	# Tant que le pointeur n'égal pas l'addresse de l'étiquette fin :
	# Charger l'addresse courante pour décoder
	beq 	s1, s2, statistiques
	mv	t0, s1	
	lw	a0, 0(t0) 			

	jal 	decoder	

	# Regarder si l'index existe dans le dictionnaire			
	mv	s4, a0
	mv 	a1, s0				# L'addresse du dictionnaire
	mv	a2, s3				# Le nombre courant d'éléments dans le tableau
	jal	index
	mv	s5, a0				# Position de la clef ou d'insertion de la clef
	mv	s6, a1				# 0 = Pas trouvé, 1 = Trouvé
	bnez 	s6, ajout_un			# if ( t1 != 0 ) -> Ajoute 1 au compte dans le dictionnaire


addresse_retourne:
	mv 	a0, s4				# La clé unique de l'instruction
	mv	a1, s0				# L'addresse du dictionnaire		
	mv 	a2, s3				# Le nombre d'élément dans le dictionnaire	
	jal 	inserer
	addi	s3, s3, 1			# + 1 élément dans le dictionnaire
	

ajout_un:
	# Ajoute un unité au compte pour la clé donnée
	slli	t1, s5, 2			# Addresse du dictionnaire + ( index * 4 )
	add	t1, s0, t1
	lhu	t0, compte(t1)			# Charge la valeur dans le dictionnaire
	addi	t0, t0, 1			# Ajoute un à cette valeur
	sh	t0, compte(t1)			# Remplace l'ancienne valeur par la nouvelle
	addi	s1, s1, 4			# Lire la prochaine instruction pour la décoder

	j 	boucle


statistiques:
	# ALU ( Clé  3 + 1 )
	ajoute_stats		(ARITH_I_KEY, 	t1			)
	ajoute_stats		(ARITH_R_KEY, 	t2			)
	add 			t3, t1, t2					# ALU total

	affichage_str		(sautLigne				)
	affichage_str		(ALUStr					)
	affichage_compte	(totalStr, 	t3,	PrintInt	)
	affichage_compte	(immediateStr,	t1, 	PrintInt	)
	affichage_compte	(registreStr, 	t2,	PrintInt	)

	# memoire ( Clé 0  + 2 )
	ajoute_stats		(LOAD_KEY, 	t1			)
	ajoute_stats		(STORE_KEY, 	t2			)
	add 			t3, t1, t2					# memoire total

	affichage_str		(sautLigne				)
	affichage_str		(memoireStr				)
	affichage_compte	(totalStr, 	t3,	PrintInt	)
	affichage_compte	(ldStr,		t1, 	PrintInt	)
	affichage_compte	(stStr, 	t2,	PrintInt	)

	# branchements ( Clé 6 + 5 + 4 )
	# goto et call partagent la clé 5 — on relit les instructions pour les séparer
	ajoute_stats		(BRANCH_COND_KEY, 	t1		)
	ajoute_stats		(BRANCH_CALL_KEY, 	t3		)	# total jal (goto + call)
	ajoute_stats		(BRANCH_RET_KEY,	t4		)

	# Compter les goto (jal rd=0) en relisant le bloc debut..fin
	li		s7, 0				# compteur goto
	la		t6, debut			# pointeur temporaire
	la		t5, fin


boucle_goto:
	beq		t6, t5, fin_goto
	lw		a3, 0(t6)
	andi		a4, a3, MASK_OPCODE
	addi		a4, a4, -BRANCH_CALL
	bnez		a4, suite_goto			# pas un jal
	li		a4, MASK_COND
	and		a4, a3, a4			# extraire rd (bits 7-11)
	bnez		a4, suite_goto			# rd != 0 -> appel, pas goto
	addi		s7, s7, 1			# rd == 0 -> goto


suite_goto:
	addi		t6, t6, 4

	j		boucle_goto


fin_goto:
	sub		t2, t3, s7			# vrais appels = total_jal - goto
	add		t5, t3, t1			# cond + total_jal
	add 		t5, t4, t5			# + retours = branchement total

	affichage_str		(sautLigne				)
	affichage_str		(branchStr				)
	affichage_compte	(totalStr, 		t5,	PrintInt)
	affichage_compte	(condStr, 		t1,	PrintInt)
	affichage_compte	(incondStr,		s7, 	PrintInt)	# goto = jal rd=0      
	affichage_compte	(appelsStr, 		t2,	PrintInt)	# vrais appels = jal rd!=0 
	affichage_compte	(retoursStr, 		t4,	PrintInt)

	# ecall ( Clé 7 )
	ajoute_stats		(ENV_KEY, 		t1		)	# ecall total
	affichage_str		(sautLigne				)
	affichage_compte	(ecallsStr, 		t1, 	PrintInt)	


fin_prgm:
	li a7, Exit
	ecall


# -------- ROUTINE --------


# Retourne une clé unique pour l'instruction donnée 
# Entrée : 
# 	a0 : l'instruction machine (32 bits) 
# Sortie :  
# 	a0 : clé unique identifiant la classe de l'instruction
	

decoder:
	test_opcode	(ARITH_R, 	ARITH_R_KEY)
	test_opcode	(ARITH_I, 	ARITH_I_KEY)
	test_opcode	(ARITH_LUI, 	ARITH_I_KEY)
	test_opcode	(ARITH_AUIPC, 	ARITH_I_KEY)
	test_opcode	(LOAD,		LOAD_KEY)
	test_opcode	(STORE,   	STORE_KEY)
	test_opcode	(BRANCH_COND,	BRANCH_COND_KEY)
	test_opcode	(BRANCH_CALL, 	BRANCH_CALL_KEY)	# goto et call ont tous les deux la clé 5   
	test_opcode	(BRANCH_RET, 	BRANCH_RET_KEY)
	test_opcode	(ENV,		ENV_KEY)

	ret



# Recherche une clé dans le dictionnaire 
#  Entrée : 
# 	a0 : clé à chercher
# 	a1 : adresse du dictionnaire
#	a2: nombre d'éléments actuellement dans le dictionnaire
# Sortie : 
#	a0 : position de la clé si trouvée, sinon position d'insertion 
#	a1 : 1 si la clé existe, 0 sinon 


index:
    	addi	sp, sp, -48
    	sd      ra, 0(sp)
    	sd      s0, 8(sp)
    	sd      s1, 16(sp)
    	sd      s2, 24(sp)
    	sd      s3, 32(sp)
    	sd      s4, 40(sp)
    	mv      s0, a0          	# clé à chercher
    	mv      s1, a1         		# adresse du dictionnaire
    	addi    s2, a2, -1     		# J = elements - 1 (fin)
    	li      s3, 0           	# I = 0  (debut)
    	li      s4, 0           	# trouvé = 0
    	

boucle_index:
    	bgt     s3, s2, fin_boucle   	# while ( I <= J ){
    	add     t0, s3, s2             	# K = ( I +  J ) / 2
    	srli    t0, t0, 1
    	slli    t1, t0, 2             	# adresse courante = addresse dictionnaire + ( K * 4 )
    	add     t1, s1, t1
   	lb      t2, t_cle(t1)        	# table[K].cle
    	beq     s0, t2, trouve
    	bgt     s0, t2, aller_droite   	# if ( clé > table[K] ) {
    	addi    s2, t0, -1            	# J = K - 1

    	j       boucle_index


aller_droite:
    	addi    s3, t0, 1            	# I = K + 1

    	j       boucle_index


trouve:
    	li      s4, 1                  	# trouvé = 1
    	mv      s3, t0                 	# position trouvée = K


fin_boucle:
    	mv      a0, s3                 	# position trouvée ou d'insertion
    	mv      a1, s4                 	# 1 si trouvé, 0 sinon
    	ld      ra, 0(sp)
    	ld      s0, 8(sp)
    	ld      s1, 16(sp)
	ld      s2, 24(sp)
	ld      s3, 32(sp)
	ld      s4, 40(sp)
	addi    sp, sp, 48

	ret


#  Insère une nouvelle clé dans le dictionnaire 
# Entrée :
# 	a0 : nouvelle clé à insérer 
#	a1 : référence vers le dictionnaire 
#	a2 : nombre d'éléments dans le dictionnaire 
# Sortie: -

inserer:
    	addi    sp, sp, -40
    	sd      ra, 0(sp)
    	sd      s0, 8(sp)
    	sd      s1, 16(sp)
    	sd      s2, 24(sp)
    	sd	s3, 32(sp)
    	mv      s0, a0          	# nouvelle clé
    	mv      s1, a1          	# addresse du dictionnaire
    	mv      s2, a2          	# nombre d'elements
    	li	s3, 0			
    	beqz    s2, inserer_debut   	# si dictionnaire vide
    	addi    t3, s2, -1      	# index = elements - 1


boucle_inserer:				
    	slli    t4, t3, 2       	# addresse de table[i]
    	add     t4, s1, t4
    	lb      t0, t_cle(t4)   	# clé courante
    	lh      t1, compte(t4)  	# compte courant
    	bgt     s0, t0, inserer_apres   # si nouvelle clé > clé courante, on a trouvé la place
    	addi    t5, t4, 4       	# addresse de table[i+1]
    	sb      t0, t_cle(t5)   	# décaler clé au prochain index
    	sh      t1, compte(t5)  	# décaler compte au prochain index
    	beqz    t3, inserer_debut  	# toutes les clés sont plus grandes -> insérer au début
    	addi    t3, t3, -1
    	
    	j       boucle_inserer


inserer_apres:
    	addi    t5, t4, 4      	 	# insérer à table[i+1]
    	sb      s0, t_cle(t5)
    	sh      s3, compte(t5)

    	j       fin_inserer


inserer_debut:
    	mv      t5, s1          	# insérer à table[0]
    	sb      s0, t_cle(t5)
    	sh      s3, compte(t5)


fin_inserer:
    	ld      ra, 0(sp)
    	ld      s0, 8(sp)
    	ld      s1, 16(sp)
    	ld      s2, 24(sp)
    	ld	s3, 32(sp)
    	addi    sp, sp, 40

    	ret
