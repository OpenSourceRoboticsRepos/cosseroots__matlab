classdef MakestateKinematicsVariationTestCase < matlab.unittest.TestCase
  %% MAKESTATEKINEMATICSVARIATIONTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Kinematics variation
    vzeta    = { rand(6, 1) , rand(6, 7), rand(6, 7, 13) }
    veta     = { rand(6, 1) , rand(6, 7), rand(6, 7, 13) }
    vetadot  = { rand(6, 1) , rand(6, 7), rand(6, 7, 13) }
    
  end
  
  
  
  %% KINEMATICS VARIATION STATE TESTS
  methods ( Test , TestTags = {'KinematicsVariation'} , ParameterCombination = 'sequential' )
    
    function makestateVzeta(obj, vzeta)
      %% MAKESTATEVZETA
      
      
      
      % Make state
      k = makestate('KinematicsVariation', vzeta);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:), IsEqualTo(vzeta));
      
    end
    
    
    function makestateVzetaVeta(obj, vzeta, veta)
      %% MAKESTATEVZETAVETA
      
      
      
      % Make state
      k = makestate('KinematicsVariation', vzeta, veta);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:) , IsEqualTo(vzeta));
      assertThat(obj, k(7:12,:,:), IsEqualTo(veta));
      
    end
    
    
    function makestateVzetaVetaVetadot(obj, vzeta, veta, vetadot)
      %% MAKESTATEVZETAVETAVETADOT
      
      
      
      % Make state
      k = makestate('KinematicsVariation', vzeta, veta, vetadot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:,:) , IsEqualTo(vzeta));
      assertThat(obj, k( 7:12,:,:), IsEqualTo(veta));
      assertThat(obj, k(13:18,:,:), IsEqualTo(vetadot));
      
    end
    
    
    function makestateVK(obj, vzeta, veta, vetadot)
      %% MAKESTATEVK
      
      
      
      % Make state
      k = makestate('KinematicsVariation', [ vzeta ; veta ; vetadot ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:,:) , IsEqualTo(vzeta));
      assertThat(obj, k( 7:12,:,:), IsEqualTo(veta));
      assertThat(obj, k(13:18,:,:), IsEqualTo(vetadot));
      
    end
    
  end
  
end
