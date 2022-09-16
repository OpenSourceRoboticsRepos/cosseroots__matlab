classdef KinematicsConsistencyTestCase < cosseroots.kinematics.CosserootsKinematicsTestCase
  %% KINEMATICSCONSISTENCYTESTCASE
  
  
  %% TEST OBJECT PROPERTIES
  properties
    
    rod_
    
    k_
    
    q_
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH METHOD
  properties ( MethodSetupParameter )
    
    g = { ...
        tformzero() ...
      , tformrand() ...
    }
    
    eta = { ...
        twistzero() ...
      , twistrand() ...
    }
    
    etadot = { ...
        twistzero() ...
      , twistrand() ...
    }
    
    q = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    qdot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    qddot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
  end
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    t = { ...
        0.0 ...
      , 10.0 ...
    }
    
    F1 = { ...
        zeros(6, 1) ...
      , 100 * ( rand(6, 1) - 0.5 ) ...
    }
    
  end
  
  
  
  %% SETUP OF EACH TEST CLASS
  methods ( TestClassSetup)
    
    function makeRod(obj)
      %% MAKEROD
      
      
      
      obj.rod_ = cosseroots.joint.elastic.Poolnoodle();
      
    end
    
  end
  
  
  
  %% SETUP OF EACH TEST METHOD
  methods ( TestMethodSetup , ParameterCombination = 'pairwise' )
    
    function makeData(obj, g, eta, etadot, q, qdot, qddot)
      %% MAKEDATA
      
      
      
      nq_ = obj.rod_.NQ;
      
      obj.k_   = makestate('kinematics', g, eta, etadot);
      obj.q_   = makestate('joint', q(nq_, 1), qdot(nq_, 1), qddot(nq_, 1));
      
    end
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test , ParameterCombination = 'pairwise' )
    
    function testForwardKinematics(obj, t)
      %% TESTFORWARDKINEMATICS
      
      
      
      ks = cosseroots.kinematics.spectral.forward(obj.rod_, t, obj.k_, obj.q_);
      ki = cosseroots.kinematics.integral.forward(obj.rod_, t, obj.k_, obj.q_);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, ks, HasSize([19, 1]));
      assertThat(obj, ki, HasSize([19, 1]));
      
      assertThat(obj, state2pos(ks) , IsEqualTo(state2pos(ki) , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(ks)   , IsEqualTo(state2vel(ki)   , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(ks), IsEqualTo(state2acc(ki), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testBackwardKinematics(obj, t, F1)
      %% TESTBACKWARDKINEMATICS
      
      
      
      nq_ = obj.rod_.NQ;
      
      [Fs, Qas] = cosseroots.kinematics.spectral.backward(obj.rod_, t, obj.k_, obj.q_, F1);
      [Fi, Qai] = cosseroots.kinematics.integral.backward(obj.rod_, t, obj.k_, obj.q_, F1);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, Fs, HasSize([6, 1]));
      assertThat(obj, Fi, HasSize([6, 1]));
      
      assertThat(obj, Qas, HasSize([nq_, 1]));
      assertThat(obj, Qai, HasSize([nq_, 1]));
      
      assertThat(obj, Fs , IsEqualTo(Fi , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, Qas, IsEqualTo(Qai, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testReconstructionKinematics(obj, t)
      %% TESTRECONSTRUCTIONKINEMATICS
      
      
      
      ns_   = 31;
      sspan = linspace(0.0, 1.0, ns_);
      
      ks = cosseroots.kinematics.spectral.reconstruction(obj.rod_, t, obj.k_, obj.q_, sspan);
      ki = cosseroots.kinematics.integral.reconstruction(obj.rod_, t, obj.k_, obj.q_, sspan);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, ks, HasSize([19, ns_]));
      assertThat(obj, ki, HasSize([19, ns_]));
      
      assertThat(obj, state2pos(ks) , IsEqualTo(state2pos(ki) , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(ks)   , IsEqualTo(state2vel(ki)   , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(ks), IsEqualTo(state2acc(ki), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
  end
  
end
