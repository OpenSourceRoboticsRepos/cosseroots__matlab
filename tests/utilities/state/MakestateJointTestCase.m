classdef MakestateJointTestCase < matlab.unittest.TestCase
  %% MAKESTATEJOINTTESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Joint
    q     = { rand(6, 1) , rand(6, 13) , rand(7, 1) , rand(7, 13) }
    qdot  = { rand(6, 1) , rand(6, 13) , rand(6, 1) , rand(6, 13) }
    qddot = { rand(6, 1) , rand(6, 13) , rand(6, 1) , rand(6, 13) }
    
  end
  
  
  
  %% JOINT STATE TESTS
  methods ( Test , TestTags = {'Joint'} , ParameterCombination = 'sequential' )
    
    function makestateQ(obj, q)
      %% MAKESTATEQ
      
      
      
      % Make state
      k = makestate('Joint', q);
      
      np = size(q, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k((1:np),:), IsEqualTo(q));
      
    end
    
    
    function makestateQQdot(obj, q, qdot)
      %% MAKESTATEQQDOT
      
      
      
      % Make state
      k = makestate('Joint', q, qdot);
      
      np = size(q, 1);
      nr = size(qdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 + (1:np),:), IsEqualTo(q));
      assertThat(obj, k(np + (1:nr),:), IsEqualTo(qdot));
      
    end
    
    
    function makestateQQdotQddot(obj, q, qdot, qddot)
      %% MAKESTATEQQDOTQDDOT
      
      
      
      % Make state
      k = makestate('Joint', q, qdot, qddot);
      
      np = size(q, 1);
      nr = size(qdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 +    + (1:np),:), IsEqualTo(q));
      assertThat(obj, k(np +    + (1:nr),:), IsEqualTo(qdot));
      assertThat(obj, k(np + nr + (1:nr),:), IsEqualTo(qddot));
      
    end
    
    
    function makestateJ(obj, q, qdot, qddot)
      %% MAKESTATEJ
      
      
      
      % Make state
      k = makestate('Joint', [ q ; qdot ; qddot ], true);
      
      np = size(q, 1);
      nr = size(qdot, 1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      assertThat(obj, k( 0 +    + (1:np),:), IsEqualTo(q));
      assertThat(obj, k(np +    + (1:nr),:), IsEqualTo(qdot));
      assertThat(obj, k(np + nr + (1:nr),:), IsEqualTo(qddot));
      
    end
    
  end
  
end
