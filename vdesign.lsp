
(defun c:DetVigaLong_V2 (/ comp_viga alt_viga cob pt_base y_fundo y_topo x_start x_end)
  (vl-load-com)
  (setq old_echo (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  ;; --- Parâmetros Padrão ---
  (setq d_comp 400.0   ; Comprimento da viga em cm (4m)
        d_alt  40.0     ; Altura da viga em cm
        d_cob  3.0      ; Cobrimento (NBR 6118)
        d_dlong 10.0    ; Diametro long (10mm)
        d_dest 6.3      ; Diametro estribo (6.3mm)
  )

  ;; --- Input de Usuário com Default ---
  (setq comp_viga (getdist (strcat "\nComprimento da viga <" (rtos d_comp) ">: ")))
  (if (not comp_viga) (setq comp_viga d_comp))
  
  (setq alt_viga (getdist (strcat "\nAltura da viga <" (rtos d_alt) ">: ")))
  (if (not alt_viga) (setq alt_viga d_alt))
  
  (setq cob (getdist (strcat "\nCobrimento <" (rtos d_cob) ">: ")))
  (if (not cob) (setq cob d_cob))

  (setq pt_base (getpoint "\nClique no ponto de inserção (Inf-Esq): "))

  (if pt_base
    (progn
      ;; 1. Coordenadas Base
      (setq y_fundo (cadr pt_base))
      (setq y_topo (+ y_fundo alt_viga))
      (setq x_start (car pt_base))
      (setq x_end (+ x_start comp_viga))
      (setq pt_fim (list x_end y_topo)) ; Ponto superior direito

      ;; 2. Desenho do Contorno de Concreto (Cor 8 - Cinza Claro)
      (entmake (list '(0 . "LWPOLYLINE") '(100 . "AcDbEntity") '(100 . "AcDbPolyline") '(90 . 4) '(70 . 1) '(62 . 8)
                     (cons 10 pt_base) 
                     (cons 10 (list x_end y_fundo)) 
                     (cons 10 pt_fim) 
                     (cons 10 (list x_start y_topo))))

      ;; 3. Armadura Unifilar Inferior e Superior (Cor 1 - Vermelho)
      (setq y_arm_inf (+ y_fundo cob))
      (setq y_arm_sup (- y_topo cob))
      
      (entmake (list '(0 . "LINE") (cons 10 (list x_start y_arm_inf)) (cons 11 (list x_end y_arm_inf)) '(62 . 1)))
      (entmake (list '(0 . "LINE") (cons 10 (list x_start y_arm_sup)) (cons 11 (list x_end y_arm_sup)) '(62 . 1)))

      ;; 4. Inserção de Cotas Automáticas (DIMLINEAR command)

      ; Cota de altura total (Lado direito)
      (command "_DIMLINEAR" 
               (list (- x_end 1.0) y_fundo) 
               (list (- x_end 1.0) y_topo) 
               (list (+ x_end 10.0) (/ (+ y_fundo y_topo) 2.0))) ; Posição da linha de cota

      ; Cota de comprimento total (Abaixo da viga)
      (command "_DIMLINEAR" 
               (list x_start (- y_fundo 1.0))
               (list x_end (- y_fundo 1.0))
               (list (/ (+ x_start x_end) 2.0) (- y_fundo 10.0))) ; Posição da linha de cota

      (command "_ZOOM" "_E")
      (princ "\n✅ Detalhamento unifilar e cotado concluído.")
    )
    (princ "\n[ERRO] Ponto base inválido.")
  )
  (setvar "CMDECHO" old_echo)
  (princ)
)

