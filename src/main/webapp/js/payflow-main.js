// PayFlow System - JavaScript Principal
document.addEventListener('DOMContentLoaded', function() {
    
    // Configuración global
    const CONFIG = {
        sessionTimeout: 30 * 60 * 1000, // 30 minutos en milisegundos
        autoSaveInterval: 2 * 60 * 1000, // 2 minutos para auto-save
        maxRetries: 3
    };
    
    // Gestión de sesión
    class SessionManager {
        constructor() {
            this.warningShown = false;
            this.init();
        }
        
        init() {
            this.setupSessionTimeout();
            this.setupActivityDetection();
        }
        
        setupSessionTimeout() {
            // Advertencia a los 25 minutos
            setTimeout(() => {
                this.showSessionWarning();
            }, CONFIG.sessionTimeout - 5 * 60 * 1000);
            
            // Cerrar sesión automáticamente a los 30 minutos
            setTimeout(() => {
                this.forceLogout();
            }, CONFIG.sessionTimeout);
        }
        
        setupActivityDetection() {
            const events = ['mousedown', 'keypress', 'scroll', 'touchstart'];
            const resetTimer = this.debounce(() => {
                this.resetSessionTimeout();
            }, 1000);
            
            events.forEach(event => {
                document.addEventListener(event, resetTimer);
            });
        }
        
        showSessionWarning() {
            if (this.warningShown) return;
            this.warningShown = true;
            
            const notification = this.createNotification(
                'warning',
                'Su sesión expirará en 5 minutos. Haga clic en cualquier parte para mantenerla activa.',
                10000
            );
            
            // Resetear warning si hay actividad
            document.addEventListener('click', () => {
                this.warningShown = false;
                this.hideNotification(notification);
            }, { once: true });
        }
        
        forceLogout() {
            this.createNotification(
                'error',
                'Su sesión ha expirado por seguridad. Será redirigido al login.',
                3000
            );
            
            setTimeout(() => {
                window.location.href = 'logout';
            }, 3000);
        }
        
        resetSessionTimeout() {
            // Reiniciar el timer de sesión
            this.warningShown = false;
        }
        
        debounce(func, wait) {
            let timeout;
            return function executedFunction(...args) {
                const later = () => {
                    clearTimeout(timeout);
                    func(...args);
                };
                clearTimeout(timeout);
                timeout = setTimeout(later, wait);
            };
        }
        
        createNotification(type, message, duration = 5000) {
            const notification = document.createElement('div');
            notification.className = `notification notification-${type}`;
            notification.innerHTML = `
                <div class="notification-content">
                    <i class="fas fa-${type === 'warning' ? 'exclamation-triangle' : 'times-circle'}"></i>
                    <span>${message}</span>
                    <button class="notification-close" onclick="this.parentElement.parentElement.remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
            `;
            
            document.body.appendChild(notification);
            
            // Auto-remove después del tiempo especificado
            if (duration > 0) {
                setTimeout(() => {
                    this.hideNotification(notification);
                }, duration);
            }
            
            return notification;
        }
        
        hideNotification(notification) {
            if (notification && notification.parentElement) {
                notification.remove();
            }
        }
    }
    
    // Validaciones de formularios
    class FormValidator {
        constructor() {
            this.init();
        }
        
        init() {
            this.setupFormValidation();
            this.setupInputFormatting();
        }
        
        setupFormValidation() {
            const forms = document.querySelectorAll('form');
            forms.forEach(form => {
                form.addEventListener('submit', (e) => {
                    if (!this.validateForm(form)) {
                        e.preventDefault();
                    }
                });
            });
        }
        
        validateForm(form) {
            let isValid = true;
            const inputs = form.querySelectorAll('input[required]');
            
            inputs.forEach(input => {
                if (!this.validateInput(input)) {
                    isValid = false;
                }
            });
            
            return isValid;
        }
        
        validateInput(input) {
            const value = input.value.trim();
            const type = input.type;
            let isValid = true;
            let message = '';
            
            // Validaciones específicas por tipo
            switch (type) {
                case 'email':
                    if (value && !this.isValidEmail(value)) {
                        isValid = false;
                        message = 'Por favor, ingrese un email válido';
                    }
                    break;
                    
                case 'tel':
                    if (value && !this.isValidPhone(value)) {
                        isValid = false;
                        message = 'Por favor, ingrese un teléfono válido';
                    }
                    break;
                    
                case 'number':
                    if (value && !this.isValidNumber(value)) {
                        isValid = false;
                        message = 'Por favor, ingrese un número válido';
                    }
                    break;
                    
                case 'text':
                    if (input.name === 'accountNumber' && value && !this.isValidAccountNumber(value)) {
                        isValid = false;
                        message = 'El número de cuenta debe tener entre 6 y 10 dígitos';
                    }
                    break;
            }
            
            // Mostrar/ocultar mensaje de error
            this.showInputError(input, isValid ? '' : message);
            
            return isValid;
        }
        
        isValidEmail(email) {
            const regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            return regex.test(email);
        }
        
        isValidPhone(phone) {
            const regex = /^[\+]?[1-9][\d]{0,15}$/;
            return regex.test(phone.replace(/[\s\-\(\)]/g, ''));
        }
        
        isValidNumber(number) {
            return !isNaN(number) && !isNaN(parseFloat(number));
        }
        
        isValidAccountNumber(account) {
            const regex = /^\d{6,10}$/;
            return regex.test(account);
        }
        
        showInputError(input, message) {
            let errorElement = input.parentElement.querySelector('.input-error');
            
            if (message) {
                if (!errorElement) {
                    errorElement = document.createElement('div');
                    errorElement.className = 'input-error';
                    input.parentElement.appendChild(errorElement);
                }
                errorElement.textContent = message;
                input.classList.add('error');
            } else {
                if (errorElement) {
                    errorElement.remove();
                }
                input.classList.remove('error');
            }
        }
        
        setupInputFormatting() {
            // Formatear números de cuenta
            const accountInputs = document.querySelectorAll('input[name="accountNumber"]');
            accountInputs.forEach(input => {
                input.addEventListener('input', (e) => {
                    e.target.value = e.target.value.replace(/\D/g, '');
                });
            });
            
            // Formatear montos
            const amountInputs = document.querySelectorAll('input[name="amount"]');
            amountInputs.forEach(input => {
                input.addEventListener('input', (e) => {
                    let value = e.target.value.replace(/[^\d.]/g, '');
                    // Permitir solo un punto decimal
                    const parts = value.split('.');
                    if (parts.length > 2) {
                        value = parts[0] + '.' + parts.slice(1).join('');
                    }
                    e.target.value = value;
                });
            });
            
            // Formatear teléfonos
            const phoneInputs = document.querySelectorAll('input[type="tel"]');
            phoneInputs.forEach(input => {
                input.addEventListener('input', (e) => {
                    let value = e.target.value.replace(/\D/g, '');
                    if (value.length > 0) {
                        if (value.length <= 3) {
                            value = value;
                        } else if (value.length <= 6) {
                            value = value.slice(0, 3) + '-' + value.slice(3);
                        } else {
                            value = value.slice(0, 3) + '-' + value.slice(3, 6) + '-' + value.slice(6, 10);
                        }
                    }
                    e.target.value = value;
                });
            });
        }
    }
    
    // Mejoras de UX
    class UXEnhancements {
        constructor() {
            this.init();
        }
        
        init() {
            this.setupLoadingStates();
            this.setupAnimations();
            this.setupTooltips();
            this.setupConfirmations();
        }
        
        setupLoadingStates() {
            const forms = document.querySelectorAll('form');
            forms.forEach(form => {
                form.addEventListener('submit', (e) => {
                    const submitBtn = form.querySelector('button[type="submit"]');
                    if (submitBtn) {
                        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Procesando...';
                        submitBtn.disabled = true;
                    }
                });
            });
        }
        
        setupAnimations() {
            // Fade in para elementos cuando aparecen en viewport
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.classList.add('fade-in');
                    }
                });
            });
            
            const animatedElements = document.querySelectorAll('.action-card, .balance-card, .security-info');
            animatedElements.forEach(el => {
                observer.observe(el);
            });
        }
        
        setupTooltips() {
            const tooltipElements = document.querySelectorAll('[data-tooltip]');
            tooltipElements.forEach(element => {
                element.addEventListener('mouseenter', (e) => {
                    this.showTooltip(e.target, e.target.dataset.tooltip);
                });
                
                element.addEventListener('mouseleave', (e) => {
                    this.hideTooltip(e.target);
                });
            });
        }
        
        showTooltip(element, text) {
            const tooltip = document.createElement('div');
            tooltip.className = 'tooltip';
            tooltip.textContent = text;
            
            document.body.appendChild(tooltip);
            
            const rect = element.getBoundingClientRect();
            tooltip.style.left = rect.left + (rect.width / 2) - (tooltip.offsetWidth / 2) + 'px';
            tooltip.style.top = rect.top - tooltip.offsetHeight - 8 + 'px';
            
            element._tooltip = tooltip;
        }
        
        hideTooltip(element) {
            if (element._tooltip) {
                element._tooltip.remove();
                delete element._tooltip;
            }
        }
        
        setupConfirmations() {
            const dangerousActions = document.querySelectorAll('[data-confirm]');
            dangerousActions.forEach(element => {
                element.addEventListener('click', (e) => {
                    const message = element.dataset.confirm || '¿Está seguro de realizar esta acción?';
                    if (!confirm(message)) {
                        e.preventDefault();
                        return false;
                    }
                });
            });
        }
    }
    
    // Utilities
    class Utils {
        static formatCurrency(amount) {
            return new Intl.NumberFormat('es-ES', {
                style: 'currency',
                currency: 'USD'
            }).format(amount);
        }
        
        static formatDate(date) {
            return new Intl.DateTimeFormat('es-ES', {
                year: 'numeric',
                month: 'long',
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit'
            }).format(date);
        }
        
        static debounce(func, wait) {
            let timeout;
            return function executedFunction(...args) {
                const later = () => {
                    clearTimeout(timeout);
                    func(...args);
                };
                clearTimeout(timeout);
                timeout = setTimeout(later, wait);
            };
        }
        
        static showNotification(message, type = 'info', duration = 5000) {
            const notification = document.createElement('div');
            notification.className = `notification notification-${type}`;
            notification.innerHTML = `
                <div class="notification-content">
                    <i class="fas fa-info-circle"></i>
                    <span>${message}</span>
                    <button class="notification-close" onclick="this.parentElement.parentElement.remove()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
            `;
            
            document.body.appendChild(notification);
            
            setTimeout(() => {
                if (notification.parentElement) {
                    notification.remove();
                }
            }, duration);
        }
    }
    
    // Inicializar componentes
    if (document.querySelector('.dashboard-page')) {
        new SessionManager();
    }
    
    new FormValidator();
    new UXEnhancements();
    
    // Hacer Utils disponible globalmente
    window.PayFlowUtils = Utils;
    
    console.log('PayFlow System cargado correctamente');
});