classdef ManipulatorTestCase < cosseroots.model.ModelTestCase
  %% MANIPULATORTESTCASE
  
  
  
  %% TEST OBJECT PROPERTIES
  properties
    
    % Manipulator model
    mdl_
    
    % State of Manipulator
    q_
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH CLASS
  properties ( ClassSetupParameter )
    
    dg = { zeros(6, 1) , -delta(6, 6) }
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH METHOD
  properties ( TestParameter )
    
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
    
    f1 = { zeros(6, 1) };
    
  end
  
  
  
  %% SETUP OF EACH TEST CLASS
  methods ( TestClassSetup)
    
    function makeModel(obj, dg)
      %% MAKEMODEL
      
      
      
      obj.mdl_ = cosseroots.model.Manipulator( ...
          'Gravity', dg ...
      );
      
    end
    
  end
  
  
  
  %% KINEMATICS TEST METHODS
  methods ( Test  , TestTags = {'kinematics'} , ParameterCombination = 'pairwise' )
    
    function testKinematicsForward(obj, qr, qrdot, qrddot)
      %% TESTKINEMATICSFORWARD
      
      
      
      qm = makeQm(obj, qr, qrdot, qrddot);
      
      mdl = obj.mdl_;
      
      kc = robotics.kinematics.forward( ...
          mdl ...
        , 0.0 ...
        , qm ...
      );
      
      kg = cosseroots.kinematics.forward( ...
          mdl.Joint{1} ...
        , 0.0 ...
        , makestate('kinematics', mdl.World.G0, twistzero(), twistzero() -adginv(mdl.World.G0) * mdl.Gravity) ...
        , qm([ mdl.Index(1).Q , mdl.Index(1).Qdot , mdl.Index(1).Qddot ]) ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, kc, HasSize([19, mdl.NBodies]));
      assertThat(obj, kg, HasSize([19, 1]));
      
      assertThat(obj, state2pos(kc(:,end)) , IsEqualTo(state2pos(kg) , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2vel(kc(:,end))   , IsEqualTo(state2vel(kg)   , 'Within', AbsoluteTolerance(5 * 1e-6)));
      assertThat(obj, state2acc(kc(:,end)), IsEqualTo(state2acc(kg), 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testKinematicsBackward(obj, qr, qrdot, qrddot, f1)
      %% TESTKINEMATICSBACKWARD
      
      
      
      qm = makeQm(obj, qr, qrdot, qrddot);
      
      mdl = obj.mdl_;
      
      % Solve the forward kinematics because we need the distal end of the rod
      k = robotics.kinematics.forward(mdl, 0.0, qm);
      
      Qac = robotics.kinematics.backward( ...
          mdl ...
        , 0.0 ...
        , k ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
      );
      
      [~, Qag] = cosseroots.kinematics.backward( ...
          mdl.Joint{1} ...
        , 0.0 ...
        , k(:,end) ...
        , qm([ mdl.Index(1).Q , mdl.Index(1).Qdot , mdl.Index(1).Qddot ]) ...
        , transpose(adg(quat2tform(tform2quat(state2pos(k(:,end)))))) * f1 ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, Qac, HasSize([mdl.Joint{1}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{1}.NQ, 1]));
      
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
  end
  
  
  
  %% DYNAMICS TEST METHODS
  methods ( Test , TestTags = {'dynamics'} , ParameterCombination = 'pairwise' )
    
    function testDynamicsIDM(obj, qr, qrdot, qrddot, f1)
      %% TESTDYNAMICSIDM
      
      
      
      qm = makeQm(obj, qr, qrdot, qrddot);
      
      mdl = obj.mdl_;
      
      Qac = robotics.dynamics.idm( ...
          mdl ...
        , 0.0 ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
      );
      
      [~, Qag] = cosseroots.dynamics.idm( ...
          mdl.Joint{1} ...
        , 0.0 ...
        , makestate('kinematics', mdl.World.G0, twistzero(), twistzero() -adginv(mdl.World.G0) * mdl.Gravity) ...
        , qm([ mdl.Index(1).Q , mdl.Index(1).Qdot , mdl.Index(1).Qddot ]) ...
        , f1 ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, Qac, HasSize([mdl.Joint{1}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{1}.NQ, 1]));
      
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
    
    function testDynamicsTIDM(obj, qr, qrdot, qrddot, f1, vqr, vqrdot, vqrddot)
      %% TESTDYNAMICSTIDM
      
      
      
      qm = makeQm(obj, qr, qrdot, qrddot);
      qvm = makeVqm(obj, qm, vqr, vqrdot, vqrddot);
      
      mdl = obj.mdl_;
      
      % Number of variations
      nv = mdl.NV;
      
      [Qac, vQac] = robotics.dynamics.tidm( ...
          mdl ...
        , 0.0 ...
        , qm ...
        , [ zeros(6, mdl.NBodies - size(f1, 2)) , f1 ] ...
        , qvm ...
      );
      
      [~, Qag, ~, vQag] = cosseroots.dynamics.tidm( ...
          mdl.Joint{1} ...
        , 0.0 ...
        , makestate('kinematics', mdl.World.G0, twistzero(), twistzero() -adginv(mdl.World.G0) * mdl.Gravity) ...
        , qm([ mdl.Index(1).Q , mdl.Index(1).Qdot , mdl.Index(1).Qddot ]) ...
        , f1 ...
        , repmat(makestate('KinematicsVariation') , [ 1 , nv ]) ...
        , qvm([ mdl.Index(1).VQ , mdl.Index(1).VQdot , mdl.Index(1).VQddot ],:) ...
        , zeros(size(f1, 1), nv) ...
      );
      
      % Assert
      import matlab.unittest.constraints.HasSize;
      import matlab.unittest.constraints.IsEqualTo;
      import matlab.unittest.constraints.AbsoluteTolerance
      import matlab.unittest.constraints.RelativeTolerance
      
      assertThat(obj, Qac, HasSize([mdl.Joint{1}.NQ, 1]));
      assertThat(obj, Qag, HasSize([mdl.Joint{1}.NQ, 1]));
      
      assertThat(obj, Qac, IsEqualTo(Qag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
      assertThat(obj, vQac, HasSize([mdl.Joint{1}.NQ, nv]));
      assertThat(obj, vQag, HasSize([mdl.Joint{1}.NQ, nv]));
      
      assertThat(obj, vQac, IsEqualTo(vQag, 'Within', AbsoluteTolerance(5 * 1e-6)));
      
    end
    
  end
  
  
  
  %% INTERNAL PREPARATION METHODS
  methods ( Access = protected )
    
    function qm = makeQm(obj, qr, qrdot, qrddot)
      %% MAKEQM
      
      
      nqr_ = obj.mdl_.Joint{1}.NQ;
      
      % State of rod
      qr_ = makestate('joint', qr(nqr_, 1), qrdot(nqr_, 1), qrddot(nqr_, 1));
      
      % State of model
      qm = [ ...
        state2pos(qr_) ; ...
        state2vel(qr_) ; ...
        state2acc(qr_) ; ...
      ];
      
    end
    
    
    function vqm = makeVqm(obj, qm, vqr, vqrdot, vqrddot)
      %% MAKEVQM
      
      
      
      nqr_ = obj.mdl_.Joint{1}.NQ;
      nv_  = obj.mdl_.NV;
      
      % Variation of rod
      vqr_ = makestate('JointVariation', vqr(nqr_, nv_), vqrdot(nqr_, nv_), vqrddot(nqr_, nv_));
      
      % Variation of model
      vqm = [ ...
        state2pos(vqr_) ; ...
        state2vel(vqr_) ; ...
        state2acc(vqr_) ; ...
      ];
      
    end
    
  end
  
end
