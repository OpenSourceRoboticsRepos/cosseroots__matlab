classdef ( Abstract , Hidden ) Joint < smms.internal.Base ...
    & smms.mixin.Drawable
  %% JOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Px1 array of joint's zero i.e., home position values
    HomePosition (:, 1) double
    
    % Px2 array of [ MIN(:) , MAX(:) ] positions limits of joint
    PositionLimits (:, 2) double
    
  end
  
  
  
  %% READ-ONLY PUBLIC PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % Body object associated to this joint
    Body (1, 1)
    
    % Number of position DoF
    PositionNumber (1, 1) double = 0
    
    % Number of velocity DoF
    VelocityNumber (1, 1) double = 0
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent ) % , SetAccess = {?smms.internal.InternalAccess} )
    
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
  properties ( Hidden, SetAccess = {?smms.internal.InternalAccess} )
    
    % parent(i) -> joint-left(i)
    % ParentToJointTransform
    Left_TForm     (4, 4) double = tformzeros()
    Left_Ad        (6, 6) double = eye(6, 6)
    
    % joint-left(i) -> parent(i)
    % JointToParentTransform
    LeftInv_TForm  (4, 4) double = tformzeros()
    LeftInv_Ad     (6, 6) double = eye(6, 6)
    
    % body(i) -> joint-right(i)
    % BodyToJointTransform
    RightInv_TForm (4, 4) double = tformzeros()
    RightInv_Ad    (6, 6) double = eye(6, 6)
    
    % joint-right(i) -> body(i)
    % JointToBodyTransform
    Right_TForm    (4, 4) double = tformzeros()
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
      
      
      
      setup(obj);
      
      T = tformImpl(obj, q);
      
    end
    
    
    function [T, eta, etadot] = forwardRNEA(obj, varargin)
      %% FORWARDRNEA
      %
      % FORWARDRNEA(JOINT, Q, QDOT, QDDOT)
      
      
      
      setup(obj);
      
      [q, qdot, qddot] = validateForwardRNEAInput(obj, varargin{:});
      
      % Go through the joint
      [T_R2L, eta, etadot] = forwardRNEAImpl(obj, q, qdot, qddot);
      
      % Calculate transformation: joint(i)-right -> joint(i)-left -> parent(i)
      T = tformmul( ...
            obj.LeftInv_TForm ...
          , T_R2L ...
        );
      
    end
    
    
    function [Fp, Qa] = backwardRNEA(obj, varargin)
      %% BACKWARDRNEA Calculate the joint's local force transport
      %
      % [FP, QA] = BACKWARDRNEA(JOINT, KC, KJ, F1) calculates the transport of
      % forces F1 on the joint's right hand side expressed in the joint's
      % deformed local frame to the joint's left-hand side expressed in the
      % joint's undeformed local frame.
      % Consequently, FP are the joint-transmitted forces on its parent joint
      % epxressed in local coordinates of the parent joint.
      %
      % [FP, QA] = BACKWARDRNEA(JOINT, T1, ETA1, ETA1DOT, Q, QDOT, QDDOT, F1)
      
      
      
      setup(obj);
      
      [T1, eta1, eta1dot, q, qdot, qddot, F1] = validateBackwardRNEAInput(obj, varargin{:});
      
      % Project forces through joint
      [F0, Qa] = backwardRNEAImpl( ...
          obj ...
        , T1, eta1, eta1dot ...
        , q, qdot, qddot ...
        , F1 ...
      );
      
      % Transform forces from joint-left to parent joint
      Fp = permute(obj.Left_Ad, [2, 1, 3]) * F0;
      
    end
    
    
    function [vzeta, veta, vetadot] = tangentForwardRNEA(obj, varargin)
      %% TANGENTFORWARDRNEA
      
      
      
      setup(obj);
      
      [ q,  qdot,  qddot] = validateForwardRNEAInput(obj, varargin{1:3});
      [vq, vqdot, vqddot] = validateTangentForwardRNEAInput(obj, varargin{4:end});
      
      [vzeta, veta, vetadot] = tangentForwardRNEAImpl( ...
          obj ...
        , q, qdot, qddot ...
        , vq, vqdot, vqddot ...
      );
      
    end
    
    
    function [vFp, vQa] = tangentBackwardRNEA(obj, varargin)
      %% TANGENTBACKWARD
      
      
      
      setup(obj);
      
      [    T1,  eta1,  eta1dot,  q,  qdot,  qddot,  F1] = validateInputBackwardRNEA(obj, varargin{1:7});
      [vzeta1, veta1, veta1dot, vq, vqdot, vqddot, vF1] = validateInputTangentBackwardRNEA(obj, varargin{8:end});
      
      % Project forces backwards through joint: F1 -> F0
      [vF0, vQa] = tangentBackwardRNEAImpl( ...
          obj ...
        , T1, eta1, eta1dot ...
        , q, qdot, qddot ...
        , F1 ...
        , vzeta1, veta1, veta1dot ...
        , vq, vqdot, vqddot ...
        , vF1 ...
      );
      
      % Transform forces on left side of joint in parent frame to forces on
      % parent body in parent frame
      vFp = permute(obj.Left_Ad, [2, 1, 3]) * vF0;
      
    end
    
    
    function q = configurationHome(obj)
      %% CONFIGURATIONHOME
      
      
      
      setup(obj);
      
      q = obj.HomePosition;
      
    end
    
    
    function q = configurationZeros(obj)
      %% CONFIGURATIONZEROS
      
      
      
      setup(obj);
      
      q = obj.HomePosition;
      
    end
    
    
    function q = configurationRand(obj)
      %% CONFIGURATIONRAND
      
      
      
      setup(obj);
      
      % Uniformly distributed random numbers within the range of position limits
      q = scaleConfiguration(obj, rand([obj.PositionNumber, 1]));
      
    end
    
    
    function q = configurationRandn(obj)
      %% CONFIGURATIONRANDN
      
      
      
      setup(obj);
      
      % Normally distributed random numbers in the position limits
      q = scaleConfiguration(obj, randn([obj.PositionNumber, 1]));
      
    end
    
  end
  
  
  
  %% INTERNAL FINAL METHODS
  methods ( Sealed, Access = protected )
    
    function n = drawNarginImpl(~)
      %% DRAWNARGINIMPL
      
      
      
      % DRAW(OBJ, T, Q)
      n = 2;
      
    end
    
    
    function hp = drawImpl(obj, ax, T, q)
      %% DRAWIMPL
      
      
      
      % Group of components
      hp = hgtransform( ...
          ax ...
        , 'Tag', obj.Name ...
        , 'Matrix', T ...
      );
      
      hl = hgtransform( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag', 'LeftSide' ...
        , 'Matrix', tformzeros() ...
      );
      hr = hgtransform( ...
          ax ...
        , 'Parent', hp ...
        , 'Tag', 'RightSide' ...
        , 'Matrix', tform(obj, q) ...
      );
      
      % For now, just draw the two coordinate frames of left and right side
      Dl = eye(3, 3);
      hd_l = gobjects(1, 3);
      hd_r = gobjects(1, 3);
      for id = 1:3
        % Left side coordinate axis
        hd_l(id) = quiver3( ...
            ax ...
          , 0, 0, 0 ...
          , Dl(1,id), Dl(2,id), Dl(3,id) ...
          , 'Color', Dl(id,:) ...
          , 'LineStyle', '--' ...
          , 'AutoScale', 'off' ...
        );
        
        hd_r(id) = quiver3( ...
            ax ...
          , 0, 0, 0 ...
          , Dl(1,id), Dl(2,id), Dl(3,id) ...
          , 'Color', Dl(id,:) ...
          , 'LineStyle', '-' ...
          , 'AutoScale', 'off' ...
        );
        
      end
      
      set(hd_l, 'Parent', hl);
      set(hd_r, 'Parent', hr);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function q = scaleConfiguration(obj, qf)
      %% SCALECONFIGURATION
      
      
      
      % Get lower and upper position limits
      a = obj.PositionLimits(:,1);
      b = obj.PositionLimits(:,2);
      
      % Per definition, position limit ranges that include -Inf or +Inf are
      % mapped onto the interval [ -1 , B ], [ A , +1 ], or [ -1 , +1 ],
      % respectively
      a(isinf(abs(a))) = -1;
      b(isinf(abs(b))) = +1;
      
      % Linear interpolation on the interval [ A , B ] for the given range of Q
      q = lerp(a, b, qf);
      
    end
    
    
    [out1, out2, out3, out4, out5, out6] = validateInputForwardRNEA(obj, varargin)
    %% VALIDATEFORWARDRNEADYNAMICSINPUT
    % 
    % [Q, QDOT, QDDOT_TAU, F1] = VALIDATEFORWARDRNEADYNAMICSINPUT(OBJ)
    % 
    % VALIDATEFORWARDRNEADYNAMICSINPUT(OBJ, Q)
    % 
    % VALIDATEFORWARDRNEADYNAMICSINPUT(OBJ, Q, QDOT)
    % 
    % VALIDATEFORWARDRNEADYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATEFORWARDRNEADYNAMICSINPUT(OBJ, Q, QDOT, QDDOT_TAU, F1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    
    
    [out1, out2, out3, out4, out5, out6, out7, out8] = validateInputBackwardRNEA(obj, varargin)
    %% VALIDATEINPUTBACKWARDRNEA
    %
    % [Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_VTAU, VF1] = VALIDATEINPUTBACKWARDRNEA(OBJ)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU, F1)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU)
    % 
    % VALIDATEINPUTBACKWARDRNEA(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU, VF1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    % 
    %   OUT5                    Description of argument OUT5
    % 
    %   OUT6                    Description of argument OUT6
    % 
    %   OUT7                    Description of argument OUT7
    % 
    %   OUT8                    Description of argument OUT8
    
  end
  
  
  
  %% ABSTRACT KINEMATICS METHODS
  methods ( Abstract, Access = protected ) 
    
    T = tformImpl(obj, q);
    
    [T, eta, etadot] = forwardRNEAImpl(obj, q, qdot, qddot);
    
    [F0, Qa] = backwardRNEAImpl(obj, T1, eta1, eta1dot, q, qdot, qddot, F1);
    
    [vT, veta, vetadot] = tangentForwardRNEAImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
    
    [vF0, vQa] = tangentBackwardRNEAImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
    
  end
  
end
