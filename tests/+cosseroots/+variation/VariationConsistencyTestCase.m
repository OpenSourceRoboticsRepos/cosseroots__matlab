classdef VariationConsistencyTestCase < cosseroots.kinematics.CosserootsKinematicsTestCase
  %% VARIATIONCONSISTENCYTESTCASE
  
  
  %% TEST OBJECT PROPERTIES
  properties
    
    rod_
    
    k_
    
    q_
    
    vk_
    
    vq_
    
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
    
    vzeta = { ...
        @(varargin) zeros(6, varargin{:}) ...
      , @(varargin) rand(6, varargin{:}) - 0.5 ...
    }
    
    veta = { ...
        @(varargin) zeros(6, varargin{:}) ...
      , @(varargin) rand(6, varargin{:}) - 0.5 ...
    }
    
    vetadot = { ...
        @(varargin) zeros(6, varargin{:}) ...
      , @(varargin) rand(6, varargin{:}) - 0.5 ...
    }
    
    vq = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    vqdot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    vqddot = { ...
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
    
    function makeData(obj, g, eta, etadot, q, qdot, qddot, vzeta, veta, vetadot, vq, vqdot, vqddot)
      %% MAKEDATA
      
      
      
      nq_ = obj.rod_.NQ;
      nv_ = 6 + nq_;
      
      obj.k_   = makestate('kinematics', g, eta, etadot);
      obj.q_   = makestate('joint', q(nq_, 1), qdot(nq_, 1), qddot(nq_, 1));
      obj.vk_  = makestate('KinematicsVariation', vzeta(nv_), veta(nv_), vetadot(nv_));
      obj.vq_  = makestate('JointVariation', vq(nq_, nv_), vqdot(nq_, nv_), vqddot(nq_, nv_));
      
    end
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test , ParameterCombination = 'pairwise' )
    
    function testForwardVariation(obj, t)
      %% TESTFORWARDVARIATION
      
      
      
      nq_ = obj.rod_.NQ;
      nv_ = 6 + nq_;
      
      vks = cosseroots.variation.spectral.forward(obj.rod_, t, obj.k_, obj.q_, obj.vk_, obj.vq_);
      vki = cosseroots.variation.integral.forward(obj.rod_, t, obj.k_, obj.q_, obj.vk_, obj.vq_);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, vks, HasSize([18, nv_]));
      assertThat(obj, vki, HasSize([18, nv_]));
      
      assertThat(obj, vk2zeta(vks)  , IsEqualTo(vk2zeta(vki)  , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(vks)   , IsEqualTo(state2vel(vki)   , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(vks), IsEqualTo(state2acc(vki), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testBackwardVariation(obj, t, F1)
      %% TESTBACKWARDVARIATION
      
      
      
      nq_ = obj.rod_.NQ;
      nv_ = 6 + nq_;
      
      vF1 = zeros(6, nv_);
      
      [vFs, vQas] = cosseroots.variation.spectral.backward(obj.rod_, t, obj.k_, obj.q_, F1, obj.vk_, obj.vq_, vF1);
      [vFi, vQai] = cosseroots.variation.integral.backward(obj.rod_, t, obj.k_, obj.q_, F1, obj.vk_, obj.vq_, vF1);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, vFs, HasSize([6, nv_]));
      assertThat(obj, vFi, HasSize([6, nv_]));
      
      assertThat(obj, vQas, HasSize([nq_, nv_]));
      assertThat(obj, vQai, HasSize([nq_, nv_]));
      
      assertThat(obj, vFs , IsEqualTo(vFi , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, vQas, IsEqualTo(vQai, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testReconstructionVariation(obj, t)
      %% TESTRECONSTRUCTIONVARIATION
      
      
      
      nq_ = obj.rod_.NQ;
      nv_ = 6 + nq_;
      
      ns_   = 31;
      sspan = linspace(0, 1, ns_);
      
      vks = cosseroots.variation.spectral.reconstruction(obj.rod_, t, obj.k_, obj.q_, obj.vk_, obj.vq_, sspan);
      vki = cosseroots.variation.integral.reconstruction(obj.rod_, t, obj.k_, obj.q_, obj.vk_, obj.vq_, sspan);
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, vks, HasSize([18, nv_, ns_]));
      assertThat(obj, vki, HasSize([18, nv_, ns_]));
      
      assertThat(obj, vk2zeta(vks)  , IsEqualTo(vk2zeta(vki)  , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(vks)   , IsEqualTo(state2vel(vki)   , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(vks), IsEqualTo(state2acc(vki), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
  end
  
end
