IF ( ( 'avalúo vigente'n Missing ) OR ( 'avalúo vigente'n = 0 ) )
RETURN 'avalúo vigente = 0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.1 )
RETURN '0 - 0.1'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.2 )
RETURN '0.1 - 0.2'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.3 )
RETURN '0.2 - 0.3'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.4 )
RETURN '0.3 - 0.4'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.5 )
RETURN '0.4 - 0.5'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.6 )
RETURN '0.5 - 0.6'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.7 )
RETURN '0.6 - 0.7'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.8 )
RETURN '0.7 - 0.8'
ELSE IF ( 'relación avalúo sim v/s vig'n < 0.9 )
RETURN '0.8 - 0.9'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.0 )
RETURN '0.9 - 1.0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.1 )
RETURN '1.0 - 1.1'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.2 )
RETURN '1.1 - 1.2'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.3 )
RETURN '1.2 - 1.3'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.4 )
RETURN '1.3 - 1.4'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.5 )
RETURN '1.4 - 1.5'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.6 )
RETURN '1.5 - 1.6'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.7 )
RETURN '1.6 - 1.7'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.8 )
RETURN '1.7 - 1.8'
ELSE IF ( 'relación avalúo sim v/s vig'n < 1.9 )
RETURN '1.8 - 1.9'
ELSE IF ( 'relación avalúo sim v/s vig'n < 2.0 )
RETURN '1.9 - 2.0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 2.2 )
RETURN '2.0 - 2.2'
ELSE IF ( 'relación avalúo sim v/s vig'n < 2.4 )
RETURN '2.2 - 2.4'
ELSE IF ( 'relación avalúo sim v/s vig'n < 2.6 )
RETURN '2.4 - 2.6'
ELSE IF ( 'relación avalúo sim v/s vig'n < 2.8 )
RETURN '2.6 - 2.8'
ELSE IF ( 'relación avalúo sim v/s vig'n < 3.0 )
RETURN '2.8 - 3.0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 3.5 )
RETURN '3.0 - 3.5'
ELSE IF ( 'relación avalúo sim v/s vig'n < 4.0 )
RETURN '3.5 - 4.0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 5.0 )
RETURN '4.0 - 5.0'
ELSE IF ( 'relación avalúo sim v/s vig'n < 10.0 )
RETURN '5.0 - 10.0'
ELSE '>= 10.0'
