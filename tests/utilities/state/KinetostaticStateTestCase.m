classdef KinetostaticStateTestCase < matlab.unittest.TestCase
  %% KINETOSTATICSTATETESTCASE
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    % Kinematics
    pos = { rand(9, 1) , rand(9, 13) }
    vel = { rand(9, 1) , rand(9, 13) }
    acc = { rand(9, 1) , rand(9, 13) }
    
    % Statics
    inrtl = { rand(6, 1) , rand(6, 13) }
    acttn = { rand(0, 1) , rand(9, 1) , rand(0, 13) , rand(9, 13) }
    
  end
  
  
  
  %% CONSTRUCTING TESTS
  methods ( Test , TestTags = {'construct'} , ParameterCombination = 'pairwise' )
    
    function testConstructP(obj, pos)
      %% TESTCONSTRUCTP
      
      
      
      % Number of states and samples
      nr = size(pos, 1);
      nc = size(pos, 2);
      
      % Make state
      k = KinetostaticState(pos);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(pos));
      assertThat(obj, state2vel(k), IsEqualTo(zeros(nr, nc)));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nr, nc)));
      
      assertThat(obj, state2inertial(k) , IsEqualTo(zeros(6, nc)));
      assertThat(obj, state2actuation(k), IsEqualTo(zeros(0, nc)));
      
    end
    
    
    function testConstructPV(obj, pos, vel)
      %% TESTCONSTRUCTPV
      
      
      
      % Number of states and samples
      nr = size(vel, 1);
      nc = max(cellfun(@(d) size(d, 2), {pos, vel}));
      
      % Make state
      k = KinetostaticState(pos, vel);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(repmat(pos, [ 1 , 1 + nc - size(pos, 2) ])));
      assertThat(obj, state2vel(k), IsEqualTo(repmat(vel, [ 1 , 1 + nc - size(vel, 2) ])));
      assertThat(obj, state2acc(k), IsEqualTo(zeros(nr, nc)));
      
      assertThat(obj, state2inertial(k) , IsEqualTo(zeros(6, nc)));
      assertThat(obj, state2actuation(k), IsEqualTo(zeros(0, nc)));
      
    end
    
    
    function testConstructPVA(obj, pos, vel, acc)
      %% TESTCONSTRUCTPVA
      
      
      
      % Number of states and samples
      nr = size(vel, 1);
      nc = max(cellfun(@(d) size(d, 2), {pos, vel, acc}));
      
      % Make state
      k = KinetostaticState(pos, vel, acc);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(repmat(pos, [ 1 , 1 + nc - size(pos, 2) ])));
      assertThat(obj, state2vel(k), IsEqualTo(repmat(vel, [ 1 , 1 + nc - size(vel, 2) ])));
      assertThat(obj, state2acc(k), IsEqualTo(repmat(acc, [ 1 , 1 + nc - size(acc, 2) ])));
      
      assertThat(obj, state2inertial(k) , IsEqualTo(zeros(6, nc)));
      assertThat(obj, state2actuation(k), IsEqualTo(zeros(0, nc)));
      
    end
    
    
    function testConstructPVAFi(obj, pos, vel, acc, inrtl)
      %% TESTCONSTRUCTPVAFI
      
      
      
      % Number of states and samples
      nr = size(vel, 1);
      nc = max(cellfun(@(d) size(d, 2), {pos, vel, acc, inrtl}));
      
      % Make state
      k = KinetostaticState(pos, vel, acc, inrtl);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(repmat(pos, [ 1 , 1 + nc - size(pos, 2) ])));
      assertThat(obj, state2vel(k), IsEqualTo(repmat(vel, [ 1 , 1 + nc - size(vel, 2) ])));
      assertThat(obj, state2acc(k), IsEqualTo(repmat(acc, [ 1 , 1 + nc - size(acc, 2) ])));
      
      assertThat(obj, state2inertial(k) , IsEqualTo(repmat(inrtl, [ 1 , 1 + nc - size(inrtl, 2) ])));
      assertThat(obj, state2actuation(k), IsEqualTo(zeros(0, nc)));
      
    end
    
    
    function testConstructPVAFiFa(obj, pos, vel, acc, inrtl, acttn)
      %% TESTCONSTRUCTPVAFIFA
      
      
      
      % Number of states and samples
      nr = size(vel, 1);
      nc = max(cellfun(@(d) size(d, 2), {pos, vel, acc, inrtl, acttn}));
      
      % Make state
      k = KinetostaticState(pos, vel, acc, inrtl, acttn);
      
      % Load constraints
      import matlab.unittest.constraints.IsEqualTo;
      
      % Assert
      assertThat(obj, state2pos(k), IsEqualTo(repmat(pos, [ 1 , 1 + nc - size(pos, 2) ])));
      assertThat(obj, state2vel(k), IsEqualTo(repmat(vel, [ 1 , 1 + nc - size(vel, 2) ])));
      assertThat(obj, state2acc(k), IsEqualTo(repmat(acc, [ 1 , 1 + nc - size(acc, 2) ])));
      
      assertThat(obj, state2inertial(k) , IsEqualTo(repmat(inrtl, [ 1 , 1 + nc - size(inrtl, 2) ])));
      assertThat(obj, state2actuation(k), IsEqualTo(repmat(acttn, [ 1 , 1 + nc - size(acttn, 2) ])));
      
    end
    
  end
  
end
