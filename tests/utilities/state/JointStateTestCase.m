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
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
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
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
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
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(vel));
      assertThat(obj, state2acc(k), IsEqualTo(acc));
      
    end
    
  end
  
  
  
  %% CASTING TESTS
  methods ( Test , TestTags = {'cast'} , ParameterCombination = 'sequential' )
    
    function testCastP(obj, pos)
      %% TESTCASTP
      
      
      
      % Number of states and samples
      nr = size(pos, 1);
      nc = size(pos, 2);
      
      % Make state
      k = JointState.cast(pos, 'split', [ nr , nr , nr ]);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(zeros(nr, nc)));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nr, nc)));
      
    end
    
    
    function testCastPV(obj, pos, vel)
      %% TESTCASTPV
      
      
      
      % Number of states and samples
      np = size(pos, 1);
      nv = size(vel, 1);
      na = size(vel, 1);
      nc = size(pos, 2);
      
      % Make state
      k = JointState.cast([ pos ; vel ], 'split', [ np , nv , na ]);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(vel));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nv, nc)));
      
    end
    
    
    function testCastPVA(obj, pos, vel, acc)
      %% TESTCASTPVA
      
      
      
      % Number of states and samples
      np = size(pos, 1);
      nv = size(vel, 1);
      na = size(acc, 1);
      
      % Make state
      k = JointState.cast([pos ; vel ; acc], 'split', [ np , nv , na ]);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.IsOfClass;
      
      % Assert
      assertThat(obj, k, IsOfClass('JointState'));
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(vel));
      assertThat(obj, state2acc(k), IsEqualTo(acc));
      
    end
    
  end
  
end
