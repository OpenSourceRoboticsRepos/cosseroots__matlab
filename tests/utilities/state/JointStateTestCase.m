classdef JointStateTestCase < matlab.unittest.TestCase
  %% JOINTSTATETESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Kinematics
    pos = { rand(9, 1) , rand(9, 13) , rand(7, 1) , rand(7, 13) }
    vel = { rand(9, 1) , rand(9, 13) , rand(6, 1) , rand(6, 13) }
    acc = { rand(9, 1) , rand(9, 13) , rand(6, 1) , rand(6, 13) }
    
  end
  
  
  
  %% CONSTRUCTING TESTS
  methods ( Test , TestTags = {'construct'} , ParameterCombination = 'sequential' )
    
    function testConstructP(obj, pos)
      %% TESTCONSTRUCTP
      
      
      
      % Number of states and samples
      nr = size(pos, 1);
      nc = size(pos, 2);
      
      % Make state
      k = JointState(pos);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(zeros(nr, nc)));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nr, nc)));
      
    end
    
    
    function testConstructPV(obj, pos, vel)
      %% TESTCONSTRUCTPV
      
      
      
      % Number of states and samples
      nr = size(vel, 1);
      nc = size(pos, 2);
      
      % Make state
      k = JointState(pos, vel);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(vel));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nr, nc)));
      
    end
    
    
    function testConstructPVA(obj, pos, vel, acc)
      %% TESTCONSTRUCTPVA
      
      
      
      % Number of states and samples
      nr = size(pos, 1);
      nc = size(pos, 2);
      
      % Make state
      k = JointState(pos, vel, acc);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(vel));
      assertThat(obj, state2acc(k), IsEqualTo(acc));
      
    end
    
  end
  
end
