classdef RigidBodyStateTestCase < matlab.unittest.TestCase
  %% RIGIDBODYSTATETESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Kinematics
    g      = { tformrand() , tformrand(13) }
    eta    = { twistrand() , twistrand(13) }
    etadot = { twistrand() , twistrand(13) }
    
  end
  
  
  
  %% CONSTRUCTING TESTS
  methods ( Test , TestTags = {'construct'} , ParameterCombination = 'sequential' )
    
    function testConstructG(obj, g)
      %% TESTCONSTRUCTG
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = RigidBodyState(g);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(zeros(6, nc)));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(6, nc)));
      
    end
    
    
    function testConstructGEta(obj, g, eta)
      %% TESTCONSTRUCTGETA
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = RigidBodyState(g, eta);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(eta));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(6, nc)));
      
    end
    
    
    function testConstructGEtaDot(obj, g, eta, etadot)
      %% TESTCONSTRUCTGETADOT
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = RigidBodyState(g, eta, etadot);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(eta));
      assertThat(obj, state2acc(k), IsEqualTo(etadot));
      
    end
    
  end
  
  
  %% CASTING TESTS
  methods ( Test , TestTags = {'cast'} , ParameterCombination = 'sequential' )
    
    function testCastG(obj, g)
      %% TESTCASTG
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = cast([ g ], 'RigidBodyState');
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(zeros(6, nc)));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(6, nc)));
      
    end
    
    
    function testCastGEta(obj, g, eta)
      %% TESTCASTGETA
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = cast([ g ; eta ], 'RigidBodyState');
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(eta));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(6, nc)));
      
    end
    
    
    function testCastGEtaEtadot(obj, g, eta, etadot)
      %% TESTCASTGETAETADOT
      
      
      
      % Number of states
      nc = size(g, 2);
      
      % Make state
      k = cast([ g ; eta ; etadot ], 'RigidBodyState');
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(g));
      assertThat(obj, state2vel(k), IsEqualTo(eta));
      assertThat(obj, state2acc(k), IsEqualTo(etadot));
      
    end
    
  end
  
end
