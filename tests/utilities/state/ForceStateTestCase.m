classdef ForceStateTestCase < matlab.unittest.TestCase
  %% FORCESTATETESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Efforts
    f  = { rand(6, 1)  , rand(6, 13) }
    fa = { rand(19, 1) , rand(19, 13) }
    
  end
  
  
  
  %% CONSTRUCTING TESTS
  methods ( Test , TestTags = {'construct'} , ParameterCombination = 'sequential' )
    
    function testConstructF(obj, f)
      %% TESTCONSTRUCTF
      
      
      
      % Number of states
      nc = size(f, 2);
      
      % Make state
      k = ForceState(f);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2inertial(k) , IsEqualTo(f));
      assertThat(obj, state2actuation(k), IsEqualTo(zeros(0, nc)));
      
    end
    
    
    function testConstructFFa(obj, f, fa)
      %% TESTCONSTRUCTFFA
      
      
      
      % Number of states
      nc = size(f, 2);
      
      % Make state
      k = ForceState(f, fa);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2inertial(k) , IsEqualTo(f));
      assertThat(obj, state2actuation(k), IsEqualTo(fa));
      
    end
    
  end
  
end
