classdef MakestateEffortVariationTestCase < matlab.unittest.TestCase
  %% MAKESTATEEFFORTVARIATIONTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Variation of effort
    vf  = { rand(6, 1) ,  rand(6, 1) , rand(6, 7) , rand( 6, 7) , rand( 6, 7, 13) , rand( 6, 7, 13) }
    vqa = { rand(0, 1) , rand(27, 1) , rand(0, 7) , rand(27, 7) , rand( 0, 7, 13) , rand(27, 7, 13) }
    
  end
  
  
  
  %% EFFORT STATE TESTS
  methods ( Test , TestTags = {'EffortVariation'} , ParameterCombination = 'sequential' )
    
    function makestateV(obj, vf)
      %% MAKESTATEVF
      
      
      
      % Make state
      k = makestate('EffortVariation', vf);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:), IsEqualTo(vf));
      
    end
    
    
    function makestateVfVqa(obj, vf, vqa)
      %% MAKESTATEVFVQA
      
      
      
      % Make state
      k = makestate('EffortVariation', vf, vqa);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:) , IsEqualTo(vf));
      assertThat(obj, k(7:end,:,:), IsEqualTo(vqa));
      
    end
    
    
    function makestateVef(obj, vf, vqa)
      %% MAKESTATEVEF
      
      
      
      % Make state
      k = makestate('EffortVariation', [ vf ; vqa ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:,:) , IsEqualTo(vf));
      assertThat(obj, k(7:end,:,:), IsEqualTo(vqa));
      
    end
    
  end
  
end
