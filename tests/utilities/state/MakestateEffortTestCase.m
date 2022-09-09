classdef MakestateEffortTestCase < matlab.unittest.TestCase
  %% MAKESTATEEFFORTTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Efforts
    f   = { rand(6, 1) , rand( 6, 1) , rand( 6, 13) }
    qa  = { rand(0, 1) , rand(27, 1) , rand(27, 13) }
    
  end
  
  
  
  %% EFFORT STATE TESTS
  methods ( Test , TestTags = {'Effort'} , ParameterCombination = 'sequential' )
    
    function makestateF(obj, f)
      %% MAKESTATEF
      
      
      
      % Make state
      k = makestate('Effort', f);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:), IsEqualTo(f));
      
    end
    
    
    function makestateFQa(obj, f, qa)
      %% MAKESTATEFQA
      
      
      
      % Make state
      k = makestate('Effort', f, qa);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:) , IsEqualTo(f));
      assertThat(obj, k(7:end,:), IsEqualTo(qa));
      
    end
    
    
    function makestateEf(obj, f, qa)
      %% MAKESTATEEF
      
      
      
      % Make state
      k = makestate('Effort', [ f ; qa ], true);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k(1:6,:) , IsEqualTo(f));
      assertThat(obj, k(7:end,:), IsEqualTo(qa));
      
    end
    
  end
  
end
