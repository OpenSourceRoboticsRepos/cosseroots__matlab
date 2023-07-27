classdef ( Abstract , Hidden ) Joint < smms.internal.Base ...
    & smms.mixin.Drawable ...
    & smms.internal.Named
  %% JOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Px1 array of joint's zero i.e., home position values
    HomePosition (:, 1) double = zeros(0, 1)
    
    % Px2 array of [ MIN(:) , MAX(:) ] positions limits of joint
    PositionLimits (:, 2) double = zeros(0, 2)
    
  end
  
  
  
  %% READ-ONLY PUBLIC PROPERTIES
  properties ( SetAccess = { ?smms.internal.InternalAccess } )
    
    % Body object associated to this joint
    Body (1, 1)
    
    % Number of position DoF
    PositionNumber (1, 1) double = 0
    
    % Number of velocity DoF
    VelocityNumber (1, 1) double = 0
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = { ?smms.internal.InternalAccess } )
    
    % parent(i) -> joint-left(i) Left_TForm
    ParentToJointTransform (4, 4) double
    % joint-left(i) -> parent(i) LeftInv_TForm
    JointToParentTransform (4, 4) double
    
    % body(i) -> joint+right(i) RightInv_TForm
    BodyToJointTransform (4, 4) double
    % joint+right(i) -> body(i) Right_TForm
    JointToBodyTransform (4, 4) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden , SetAccess = { ?smms.internal.InternalAccess } )
    
    % parent(i) -> joint-left(i)
    % ParentToJointTransform
    Left_TForm     (4, 4) double = eye(4, 4)
    Left_Ad        (6, 6) double = eye(6, 6)
    
    % joint-left(i) -> parent(i)
    % JointToParentTransform
    LeftInv_TForm  (4, 4) double = eye(4, 4)
    LeftInv_Ad     (6, 6) double = eye(6, 6)
    
    % body(i) -> joint-right(i)
    % BodyToJointTransform
    RightInv_TForm (4, 4) double = eye(4, 4)
    RightInv_Ad    (6, 6) double = eye(6, 6)
    
    % joint-right(i) -> body(i)
    % JointToBodyTransform
    Right_TForm    (4, 4) double = eye(4, 4)
    Right_Ad       (6, 6) double = eye(6, 6)
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.ParentToJointTransform(obj, v)
      %% SET.PARENTTOJOINTTRANSFORM
      
      
      
      obj.Left_TForm    = v;
      obj.LeftInv_TForm = tform2inv(obj.Left_TForm);
      
      obj.Left_Ad       = Ad(obj.Left_TForm);
      obj.LeftInv_Ad    = Ad(obj.LeftInv_TForm);
      
    end


    function set.JointToParentTransform(obj, v)
      %% SET.JOINTTOPARENTTRANSFORM
      
      
      
      obj.LeftInv_TForm = v;
      obj.Left_TForm    = tform2inv(obj.LeftInv_TForm);
      
      obj.LeftInv_Ad    = Ad(obj.LeftInv_TForm);
      obj.Left_Ad       = Ad(obj.Left_TForm);
      
    end


    function set.JointToBodyTransform(obj, v)
      %% SET.JOINTTOBODYTRANSFORM
      
      
      
      obj.Right_TForm    = v;
      obj.RightInv_TForm = tform2inv(v);
      
      obj.Right_Ad       = Ad(obj.Right_TForm);
      obj.RightInv_Ad    = Ad(obj.RightInv_TForm);
      
    end


    function set.BodyToJointTransform(obj, v)
      %% SET.BODYTOJOINTTRANSFORM
      
      
      
      obj.RightInv_TForm = v;
      obj.Right_TForm    = tform2inv(v);
      
      obj.RightInv_Ad    = Ad(obj.RightInv_TForm);
      obj.Right_Ad       = Ad(obj.Right_TForm);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.ParentToJointTransform(obj)
      %% PARENTTOJOINTTRANSFORM
      
      
      
      v = obj.Left_TForm;
      
    end
    
    
    function v = get.JointToParentTransform(obj)
      %% GET.JOINTTOPARENTTRANSFORM
      
      
      
      v = obj.LeftInv_TForm;
      
    end
    
    
    function v = get.JointToBodyTransform(obj)
      %% GET.JOINTTOBODYTRANSFORM
      
      
      
      v = obj.Right_TForm;
      
    end
    
    
    function v = get.BodyToJointTransform(obj)
      %% GET.BODYTOJOINTTRANSFORM
      
      
      
      v = obj.RightInv_TForm;
      
    end
    
  end
  
  
  
  %% KINEMATICS MHETODS
  methods ( Sealed )
    
    function T = tform(obj, q)
      %% TFORM
      
      
      
      prepareObjectForUse(obj);
      
      T = tformImpl(obj, q);
      
      % Remove singular values
      T(issingular(T, 100 * eps(class(T)))) = 0;
      
    end
    
    
    [T, eta, etadot] = reconstructKinematics(obj, q, T0, qdot, eta0, qddot, eta0dot, varargin);
      %% RECONSTRUCTKINEMATICS
    
    
    function [T, eta, etadot] = forwardRNEA(obj, varargin)
      %% FORWARDRNEA
      %
      % FORWARDRNEA(JOINT, XQ)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   XQ                      XQ = { Q , QDOT , QDDOT }
      
      
      
      narginchk(1, 2);
      
      prepareObjectForUse(obj);
      
      xq = validateInputForwardRNEA(obj, varargin{:});
      
      % Go through the joint
      [T, eta, etadot] = forwardRNEAImpl(obj, xq);
      
      % Remove singular values
      T(issingular(T, 100 * eps(class(T)))) = 0;
      
    end
    
    
    function [F0, Qa] = backwardRNEA(obj, varargin)
      %% BACKWARDRNEA Calculate the joint's local force transport
      %
      % [FP, QA] = BACKWARDRNEA(JOINT, X1, XQ, F1)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   X1                      X1 = { T1 , ETA1 , ETA1DOT }
      %
      %   XQ                      XQ = {  Q , QDOT , QDDOT   }
      %
      %   F1                      F1
      
      
      
      narginchk(1, 4);
      
      prepareObjectForUse(obj);
      
      [x1, xq, F1] = validateInputBackwardRNEA(obj, varargin{:});
      
      % Project forces through joint
      [F0, Qa] = backwardRNEAImpl( ...
          obj ...
        , x1 ...
        , xq ...
        , F1 ...
      );
      
    end
    
    
    [T, eta, etadot, vzeta, veta, vetadot] = tangentReconstructKinematics(obj, q, T0, qdot, eta0, qddot, eta0dot, vq, vzeta0, vqdot, veta0, vqddot, veta0dot, varargin);
      %% TANGENTRECONSTRUCTKINEMATICS
    
    
    function [T, eta, etadot, vzeta, veta, vetadot] = tangentForwardRNEA(obj, varargin)
      %% TANGENTFORWARDRNEA
      %
      % [T, ETA, ETADOT, VZETA, VETA, VETADOT] = TANGENTFORWARDRNEA(JOINT, XQ, VXQ)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   XQ                      XQ  = {  Q ,  QDOT ,  QDDOT }
      %
      %   VXQ                     VXQ = { VQ , VQDOT , VQDDOT }
      
      
      
      narginchk(1, 3);
      nargoutchk(0, 6);
      
      prepareObjectForUse(obj);
      
      [xq, vxq] = validateInputForwardRNEA(obj, varargin{:});
      
      [T, eta, etadot, vzeta, veta, vetadot] = tangentForwardRNEAImpl( ...
          obj ...
        , xq ...
        , vxq ...
      );
      
    end
    
    
    function [F0, Qa, vF0, vQa] = tangentBackwardRNEA(obj, varargin)
      %% TANGENTBACKWARD
      %
      % [VF0, VQA] = BACKWARDRNEA(JOINT, X1, XQ, F1, VX1, VQ, VF1)
      %
      % Inputs:
      % 
      %   JOINT                   Joint object.
      %
      %   X1                      X1 = { T1 , ETA1 , ETA1DOT }
      %
      %   XQ                      XQ = {  Q , QDOT , QDDOT   }
      %
      %   F1                      F1
      %
      %   VX1                     VX1 = { VZETA1 , VETA1 , VETA1DOT }
      %
      %   VXQ                     VXQ = { VQ     , VQDOT , VQDDOT   }
      %
      %   VF1                     VF1
      
      
      
      narginchk(1, 7);
      
      prepareObjectForUse(obj);
      
      [x1, xq, F1, vx1, vq1, vF1] = validateInputBackwardRNEA(obj, varargin{:});
      
      % Project forces backwards through joint: F1 -> F0
      [F0, Qa, vF0, vQa] = tangentBackwardRNEAImpl( ...
          obj ...
        , x1 ...
        , xq ...
        , F1 ...
        , vx1 ...
        , vq1 ...
        , vF1 ...
      );
      
    end
    
    
    function q = configurationHome(obj, n)
      %% CONFIGURATIONHOME
      
      
      
      prepareObjectForUse(obj);
      
      % CONFIGURATIONHOME(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      q = repmat(obj.HomePosition, [1, n]);
      
    end
    
    
    function q = configurationZeros(obj, n)
      %% CONFIGURATIONZEROS
      
      
      
      prepareObjectForUse(obj);
      
      % CONFIGURATIONZEROS(OBJ)
      if nargin < 2 || isempty(n)
        n = 1;
      end
      
      q = scaleConfiguration(obj, configurationZerosImpl(obj, n));
      
    end
    
    
    function q = configurationRand(obj, varargin)
      %% CONFIGURATIONRAND
      
      
      
      prepareObjectForUse(obj);
      
      % CONFIGURATIONRAND(OBJ)
      % CONFIGURATIONRAND(OBJ, N)
      % CONFIGURATIONRAND(OBJ, S)
      % CONFIGURATIONRAND(OBJ, S, N)
      narginchk(1, Inf);
      
      % Check if there is a random seed generator object in any of the arguments
      [s, args, nargs] = objectcheck('RandStream', varargin{:});
      if isempty(s)
        s = RandStream.getGlobalStream();
      end
      
      % Get number of states
      n = 1;
      if nargs > 0 && ~isempty(args{1})
        n = args{1};
        args(1) = [];
      end
      
      % Uniformly distributed random numbers within the range of position limits
      q = scaleConfiguration(obj, configurationRandImpl(obj, s, n, args{:}));
      
    end
    
    
    function q = configurationRandn(obj, varargin)
      %% CONFIGURATIONRANDN
      
      
      
      prepareObjectForUse(obj);
      
      % CONFIGURATIONRANDN(OBJ)
      % CONFIGURATIONRANDN(OBJ, N)
      % CONFIGURATIONRANDN(OBJ, S)
      % CONFIGURATIONRANDN(OBJ, S, N)
      narginchk(1, Inf);
      
      % CONFIGURATIONRANDN(___)
      % Q = CONFIGURATIONRANDN(___)
      nargoutchk(0, 1);
      
      % Check if there is a random seed generator object in any of the arguments
      [s, args, nargs] = objectcheck('RandStream', varargin{:});
      if isempty(s)
        s = RandStream.getGlobalStream();
      end
      
      % Get number of states
      n = 1;
      if nargs > 0
        n = args{1};
        args(1) = [];
      end
      
      % Normally distributed random numbers in the position limits
      q = scaleConfiguration(obj, configurationRandnImpl(obj, s, n, args{:}));
      
    end
    
  end
  
  
  
  %% INTERNAL FINAL METHODS
  methods ( Sealed, Access = protected )
    
    function hp = drawImpl(obj, ax, q, varargin)
      %% DRAWIMPL
      
      
      
      % Group of components
      hp = hggroup( ...
          ax ...
        , 'Tag', obj.Name ...
      );
      
      hl = hggroup( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag'   , 'LeftSide' ...
      );
      hd = hggroup( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag'   , 'Deformation' ...
      );
      hr = hgtransform( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag'   , 'RightSide' ...
        , 'Matrix', tform(obj, q) ...
      );
      
      % For now, just draw the two coordinate frames of left and right side
      Da = 0.2 * eye(3, 3);
      Dc = eye(3, 3);
      hd_l = gobjects(1, 3);
      hd_r = gobjects(1, 3);
      for id = 1:3
        % Left side coordinate axis
        hd_l(id) = plot3( ...
            ax ...
          , [ 0 , Da(1,id) ], [ 0 , Da(2,id) ], [ 0 , Da(3,id) ] ...
          , 'Color'     , Dc(:,id) ...
          , 'LineStyle'   , '--' ...
          , 'Tag'         , sprintf('Axis %0.f', id) ...
          , 'Clipping'    , 'off' ...
          , 'Parent'      , hl ...
        );
        hd_l(id).Annotation.LegendInformation.IconDisplayStyle = 'off';
        
        hd_r(id) = plot3( ...
            ax ...
          , [ 0 , Da(1,id) ], [ 0 , Da(2,id) ], [ 0 , Da(3,id) ] ...
          , 'Color'     , Dc(:,id) ...
          , 'LineStyle'   , '-' ...
          , 'Tag'         , sprintf('Axis %0.f', id) ...
          , 'Clipping'    , 'off' ...
          , 'Parent'      , hl ...
        );
        hd_r(id).Annotation.LegendInformation.IconDisplayStyle = 'off';
        
      end
      
      hd_d = drawDeformation(obj, ax, q, varargin{:});
      
      set(hd_l, 'Parent', hl);
      set(hd_d, 'Parent', hd);
      set(hd_r, 'Parent', hr);
      
    end
    
    
    function redrawImpl(obj, h, q, varargin)
      %% REDRAWIMPL
      
      
      % Simply update the transformation of the joint's right side
      set(findobj(h, 'Tag', 'RightSide'), 'Matrix', tform(obj, q));
      
      % And redraw the deformation drawing
      redrawDeformationImpl(obj, findobj(h, 'Tag', 'Deformation'), q, varargin{:});
      
    end
    
    
    function hp = drawDeformation(obj, ax, q, varargin)
      %% DRAWDEFORMATION
      
      
      hp = drawDeformationImpl(obj, ax, q, varargin{:});
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function q = scaleConfiguration(obj, qf)
      %% SCALECONFIGURATION
      
      
      
      % Get lower and upper position limits
      a = obj.PositionLimits(:,1);
      b = obj.PositionLimits(:,2);
      
      % Copy to initialize output
      q = qf;
      
      % Find where limits are not infinity
      qninf = ~( isinf(abs(a)) | isinf(abs(b)) );
      
      % Scale only coordinates where its limits are not infinity
      qc = limit(q(qninf), -1.0, +1.0);
      q(qninf) = a(qninf) + ( b(qninf) - a(qninf) ) ./ 2 .* ( qc + 1 );
      
    end
    
    
    function hp = drawDeformationImpl(obj, ax, q, varargin)
      %% DRAWDEFORMATIONIMPL
      
      
      hp = hggroup( ...
          ax ...
        , 'Tag', 'Deformation' ...
      );
      
    end
    
    
    function redrawDeformationImpl(obj, h, q, varargin)
      %% REDRAWDEFORMATIONIMPL
      
      
    end
    
    
    [xq, vxq] = validateInputForwardRNEA(obj, varargin)
    
    
    [x1, xq, F1, vx1, vxq, vF1] = validateInputBackwardRNEA(obj, varargin)
    
  end
  
  
  
  %% ABSTRACT CONFIGURATION METHODS
  methods ( Access = protected )
    
    function q = configurationZerosImpl(obj, n)
      %% CONFIGURATIONZEROSIMPL
      
      
      
      q = zeros(obj.PositionNumber, n);
      
    end
    
    
    function q = configurationRandImpl(obj, s, n, varargin)
      %% CONFIGURATIONRANDIMPL
      
      
      
      q = 2 * ( rand(s, obj.PositionNumber, n, varargin{:}) - 0.5 );
      
    end
    
    
    function q = configurationRandnImpl(obj, s, n, varargin)
      %% CONFIGURATIONRANDNIMPL
      
      
      
      q = 2 * ( randn(s, obj.PositionNumber, n, varargin{:}) - 0.5 );
      
    end
    
  end
  
  
  
  %% ABSTRACT KINEMATICS METHODS
  methods ( Abstract, Access = protected ) 
    
    T = tformImpl(obj, q);
    
    [T, eta, etadot] = reconstructKinematicsImpl(obj, q, T0, qdot, eta0, qddot, eta0dot, varargin);
    
    [T, eta, etadot] = forwardRNEAImpl(obj, q, qdot, qddot);
    
    [F0, Qa] = backwardRNEAImpl(obj, T1, eta1, eta1dot, q, qdot, qddot, F1);
    
    [T, eta, etadot, vzeta, veta, vetadot] = tangentReconstructKinematicsImpl(obj, q, T0, qdot, eta0, qddot, eta0dot, vq, vzeta0, vqdot, veta0, vqddot, veta0dot, varargin);
    
    [T, eta, etadot, vzeta, veta, vetadot] = tangentForwardRNEAImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
    
    [F0, Qa, vF0, vQa] = tangentBackwardRNEAImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
    
  end
  
end
