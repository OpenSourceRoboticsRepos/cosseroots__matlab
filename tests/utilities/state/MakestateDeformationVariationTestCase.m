classdef MakestateDeformationVariationTestCase < matlab.unittest.TestCase
  %% MAKESTATEDEFORMATIONVARIATIONTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Deformation variation
    ve     = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) }
    vedot  = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) }
    veddot = { rand(6, 1) , rand(6, 7) , rand(6, 7, 13) }
    
  end
  
  
  
  %% DEFORMATION VARIATION STATE TESTS
  methods ( Test , TestTags = {'DeformationVariation'} , ParameterCombination = 'sequential' )
    
    function makestateVe(obj, ve)
      %% MAKESTATEVE
      
      
      
      % Make state
      k = makestate('DeformationVariation', ve);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:), IsEqualTo(ve));
      
    end
    
    
    function makestateVeVetadot(obj, ve, vedot)
      %% MAKESTATEVEVETADOT
      
      
      
      % Make state
      k = makestate('DeformationVariation', ve, vedot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:) , IsEqualTo(ve));
      assertThat(obj, k(7:12,:,:), IsEqualTo(vedot));
      
    end
    
    
    function makestateVeVetadotVetaddot(obj, ve, vedot, veddot)
      %% MAKESTATEVEVETADOTVETADDOT
      
      
      
      % Make state
      k = makestate('DeformationVariation', ve, vedot, veddot);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:,:) , IsEqualTo(ve));
      assertThat(obj, k( 7:12,:,:), IsEqualTo(vedot));
      assertThat(obj, k(13:18,:,:), IsEqualTo(veddot));
      
    end
    
    
    function makestateVD(obj, ve, vedot, veddot)
      %% MAKESTATEVD
      
      
      
      % Make state
      k = makestate('DeformationVariation', [ ve ; vedot ; veddot ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 1:6,:,:) , IsEqualTo(ve));
      assertThat(obj, k( 7:12,:,:), IsEqualTo(vedot));
      assertThat(obj, k(13:18,:,:), IsEqualTo(veddot));
      
    end
    
  end
  
end
