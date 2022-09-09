classdef IDMConsistencyTestCase < cosseroots.dynamics.CosserootsDynamicsTestCase
  %% IDMCONSISTENCYTESTCASE
  
  
  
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
  methods ( TestClassSetup )
    
    function makeRod(obj)
      %% MAKEROD
      
      
      
      obj.rod_ = cosseroots.joint.elastic.rod.Poolnoodle();
      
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
  methods ( Test )
    
    function testIDM(obj, t, F1)
      %% TESTIDM
      
      
      
      [Fs, Qas] = cosseroots.dynamics.spectral.idm(obj.rod_, t, obj.k_, obj.q_, F1);
      [Fi, Qai] = cosseroots.dynamics.integral.idm(obj.rod_, t, obj.k_, obj.q_, F1);
      
      % Assert
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      assertThat(obj, Fs , IsEqualTo(Fi , 'Within', AbsoluteTolerance(10 * 1e-6)));% & RelativeTolerance(0.02)));
      assertThat(obj, Qas, IsEqualTo(Qai, 'Within', AbsoluteTolerance(10 * 1e-6)));% & RelativeTolerance(0.02)));
      
    end
    
  end
  
end
