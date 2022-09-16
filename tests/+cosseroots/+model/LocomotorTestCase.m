classdef LocomotorTestCase < cosseroots.model.ModelTestCase ...
    & matlab.unittest.RandomClassTestCase
  %% LOCOMOTORTESTCASE
  
  
  
  %% TEST OBJECT PROPERTIES
  properties
    
    % Locomotor model
    mdl_
    
    % State of locomotor
    q_
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH CLASS
  properties ( ClassSetupParameter )
    
    dg = { zeros(6, 1) , -delta(6, 6) }
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH METHOD
  properties ( TestParameter )
    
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
    
    qr = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    qrdot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    qrddot = { ...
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
    
    vqr = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    vqrdot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
    vqrddot = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
    
  end
  
  
  
  %% TEST PARAMETERS
  properties ( TestParameter )
    
    f1 = { zeros(6, 1) , rand(6, 1) };
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = LocomotorTestCase()
      %% LOCOMOTORTESTCASE
      
      
      
      obj@cosseroots.model.ModelTestCase();
      obj@matlab.unittest.RandomClassTestCase(4, 'twister');
      
    end
    
  end
  
  
  
  %% SETUP OF EACH TEST CLASS
  methods ( TestClassSetup)
    
    function makeModel(obj, dg)
      %% MAKEMODEL
      
      
      
      obj.mdl_ = cosseroots.model.Locomotor( ...
          'Gravity', dg ...
      );
      
    end
    
  end
  
  
  
  %% KINEMATICS TEST METHODS
  methods ( Test  , TestTags = {'kinematics'} , ParameterCombination = 'pairwise' )
    
    function testKinematicsForward(obj, g, eta, etadot, qr, qrdot, qrddot)
      %% TESTKINEMATICSFORWARD
      
      
      
      mdl = obj.mdl_;
      
      qm = makeQm(obj, g, eta, etadot, qr, qrdot, qrddot);
      
      kc = robotics.kinematics.forward( ...
          mdl ...
        , 0.0 ...
        , qm ...
      );
      
      kg = cosseroots.kinematics.forward( ...
          mdl.Joint{2} ...
        , 0.0 ...
        , makestate('kinematics', qm(mdl.Index(1).Q), qm(mdl.Index(1).Qdot), qm(mdl.Index(1).Qddot) - adginv(g) * mdl.Gravity) ...
        , qm([ mdl.Index(2).Q , mdl.Index(2).Qdot , mdl.Index(2).Qddot ]) ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, kc, HasSize([19, mdl.NBodies]));
      assertThat(obj, kg, HasSize([19, 1]));
      
      assertThat(obj, state2pos(kc(:,end)), IsEqualTo(state2pos(kg), 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(kc(:,end)), IsEqualTo(state2vel(kg), 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(kc(:,end)), IsEqualTo(state2acc(kg), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testKinematicsBackward(obj, g, eta, etadot, qr, qrdot, qrddot, f1)
      %% TESTKINEMATICSBACKWARD
      
      
      
      qm = makeQm(obj, g, eta, etadot, qr, qrdot, qrddot);
      
      mdl = obj.mdl_;
      
      % Solve the forward kinematics because we need the distal end of the rod
      k = robotics.kinematics.forward(mdl, 0.0, qm);
      
      [F0c, Qac] = robotics.kinematics.backward( ...
          mdl ...
        , 0.0 ...
        , k ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
      );
      
      [F0g, Qag] = cosseroots.kinematics.backward( ...
          mdl.Joint{2} ...
        , 0.0 ...
        , k(:,end) ...
        , qm([ mdl.Index(2).Q , mdl.Index(2).Qdot , mdl.Index(2).Qddot ]) ...
        , transpose(adg(quat2tform(tform2quat(state2pos(k(:,end)))))) * f1 ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, F0c, HasSize([6, 1]));
      assertThat(obj, F0g, HasSize([6, 1]));
      
      assertThat(obj, Qac, HasSize([mdl.Joint{2}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{2}.NQ, 1]));
      
      assertThat(obj, F0c, IsEqualTo(F0g, 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
  end
  
  
  
  %% DYNAMICS TEST METHODS
  methods ( Test , TestTags = {'dynamics'} , ParameterCombination = 'pairwise' )
    
    function testDynamicsIDM(obj, g, eta, etadot, qr, qrdot, qrddot, f1)
      %% TESTDYNAMICSIDM
      
      
      
      qm = makeQm(obj, g, eta, etadot, qr, qrdot, qrddot);
      
      mdl = obj.mdl_;
      
      [F0c, Qac] = robotics.dynamics.idm( ...
          mdl ...
        , 0.0 ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
      );
      
      [F0g, Qag] = cosseroots.dynamics.idm( ...
          mdl.Joint{2} ...
        , 0.0 ...
        , makestate('kinematics', qm(mdl.Index(1).Q), qm(mdl.Index(1).Qdot), qm(mdl.Index(1).Qddot) - adginv(g) * mdl.Gravity) ...
        , makestate('joint', qm(mdl.Index(2).Q), qm(mdl.Index(2).Qdot), qm(mdl.Index(2).Qddot)) ...
        , f1 ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, F0c, HasSize([6, 1]));
      assertThat(obj, F0g, HasSize([6, 1]));
      
      assertThat(obj, Qac, HasSize([mdl.Joint{2}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{2}.NQ, 1]));
      
      assertThat(obj, F0c, IsEqualTo(F0g, 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testDynamicsTIDM(obj, g, eta, etadot, qr, qrdot, qrddot, f1, vzeta, veta, vetadot, vqr, vqrdot, vqrddot)
      %% TESTDYNAMICSTIDM
      
      
      
      qm = makeQm(obj, g, eta, etadot, qr, qrdot, qrddot);
      qvm = makeVqm(obj, qm, vzeta, veta, vetadot, vqr, vqrdot, vqrddot);
      
      mdl = obj.mdl_;
      
      % Number of variations
      nv = mdl.NV;
      
      [F0c, Qac, vF0c, vQac] = robotics.dynamics.tidm( ...
          mdl ...
        , 0.0 ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
        , qvm ...
      );
      
      [F0g, Qag, vF0g, vQag] = cosseroots.dynamics.tidm( ...
          mdl.Joint{2} ...
        , 0.0 ...
        , makestate('kinematics', qm(mdl.Index(1).Q), qm(mdl.Index(1).Qdot), qm(mdl.Index(1).Qddot) - adginv(g) * mdl.Gravity) ...
        , qm([ mdl.Index(2).Q , mdl.Index(2).Qdot , mdl.Index(2).Qddot ]) ...
        , f1 ...
        , makestate('KinematicsVariation', qvm(mdl.Index(1).VQ,:), qvm(mdl.Index(1).VQdot,:), qvm(mdl.Index(1).VQddot,:) + permute(pagemult(ady(qvm(mdl.Index(1).VQ,:)), adginv(g) * mdl.Gravity), [1, 3, 2])) ...
        , qvm([ mdl.Index(2).VQ , mdl.Index(2).VQdot , mdl.Index(2).VQddot ],:) ...
        , zeros(size(f1, 1), nv) ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, F0c, HasSize([6, 1]));
      assertThat(obj, F0g, HasSize([6, 1]));
      
      assertThat(obj, Qac, HasSize([mdl.Joint{2}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{2}.NQ, 1]));
      
      assertThat(obj, F0c, IsEqualTo(F0g, 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
      assertThat(obj, vF0c, HasSize([6, nv]));
      assertThat(obj, vF0g, HasSize([6, nv]));
      
      assertThat(obj, vQac, HasSize([mdl.Joint{2}.NQ, nv]));
      assertThat(obj, vQag, HasSize([mdl.Joint{2}.NQ, nv]));
      
      assertThat(obj, vF0c, IsEqualTo(vF0g, 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, vQac, IsEqualTo(vQag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
  end
  
  
  
  %% INTERNAL PREPARATION METHODS
  methods ( Access = protected )
    
    function qm = makeQm(obj, g, eta, etadot, qr, qrdot, qrddot)
      %% MAKEQM
      
      
      nqr_ = obj.mdl_.Joint{2}.NQ;
      
      % State of free joint
      qf_ = makestate('joint', g, eta, etadot);
      % State of rod
      qr_ = makestate('joint', qr(nqr_, 1), qrdot(nqr_, 1), qrddot(nqr_, 1));
      
      % State of model
      qm = [ ...
        state2pos(qf_) ; ...
        state2pos(qr_) ; ...
        state2vel(qf_) ; ...
        state2vel(qr_) ; ...
        state2acc(qf_) ; ...
        state2acc(qr_) ; ...
      ];
      
    end
    
    
    function vqm = makeVqm(obj, qm, vzeta, veta, vetadot, vqr, vqrdot, vqrddot)
      %% MAKEVQM
      
      
      
      nqr_ = obj.mdl_.Joint{2}.NQ;
      nv_  = obj.mdl_.NV;
      
      % Variation of free joint
      vqf_ = makestate('JointVariation', vzeta(nv_), veta(nv_), vetadot(nv_));
      % Variation of rod
      vqr_ = makestate('JointVariation', vqr(nqr_, nv_), vqrdot(nqr_, nv_), vqrddot(nqr_, nv_));
      
      % Variation of model
      vqm = [ ...
        state2pos(vqf_) ; ...
        state2pos(vqr_) ; ...
        state2vel(vqf_) ; ...
        state2vel(vqr_) ; ...
        state2acc(vqf_) ; ...
        state2acc(vqr_) ; ...
      ];
      
    end
    
  end
  
end
