import { Navigate } from 'react-router-dom';
import { AppPath } from 'twenty-shared/types';

// Relvo does not include Twenty's Cal.com booking step.
// Keep old /book-call links working by redirecting to plan selection.
export const BookCall = () => <Navigate to={AppPath.PlanRequired} replace />;
