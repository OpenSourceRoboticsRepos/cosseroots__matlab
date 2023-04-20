classdef SMMSAlgorithms < smms.internal.InternalAccess
  %% SMMSALGORITHMS
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    tau = inverseDynamics(robot, q, qdot, qddot, fext)
    
    [tau, vtau] = tangentInverseDynamics(robot, q, qdot, qddot, fext, vq, vqdot, vqddot, vfext)
    
    [T, V, Vdot] = forwardRNEA(robot, q, qdot, qddot)
    
    [T, V, A, vZ, vV, vVdot] = tangentForwardRNEA(robot, q, qdot, qddot, vq, vqdot, vqddot);
    
  end
  
end
