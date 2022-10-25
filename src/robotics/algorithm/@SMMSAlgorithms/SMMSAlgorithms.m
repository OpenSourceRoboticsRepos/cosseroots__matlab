classdef SMMSAlgorithms < smms.internal.InternalAccess
  %% SMMSALGORITHMS
  
  
  
  %% STATIC METHODS
  methods ( Static )
    
    tau = inverseDynamics(robot, q, qdot, qddot, fext)
    
    [tau, vtau] = tangentInverseDynamics(robot, q, qdot, qddot, fext, vq, vqdot, vqddot, vfext)
    
    [T, eta, etadot] = forwardRNEA(robot, q, qdot, qddot)
    
  end
  
end
